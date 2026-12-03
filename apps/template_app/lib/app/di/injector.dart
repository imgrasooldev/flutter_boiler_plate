import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';
import 'package:kit_network/kit_network.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../database/app_database.dart';
import '../router/app_router.dart';

/// The service locator. Only the composition root (this folder) and module
/// files call it; pages and blocs receive everything through constructors.
final GetIt di = GetIt.instance;

/// Wires the app for its [AppConfig.dataMode]:
///
/// | Registered                     | offline       | online  | hybrid  |
/// |--------------------------------|:-------------:|:-------:|:-------:|
/// | Database, prefs, clock, ids    |       ✓       |    ✓    |    ✓    |
/// | Analytics, remote config       | ✓ (defaults)  |    ✓    |    ✓    |
/// | Connectivity                   | always online |    ✓    |    ✓    |
/// | ApiClient, tokens, session     |               |    ✓    |    ✓    |
/// | Outbox, SyncEngine             |               |         |    ✓    |
///
/// Modules are filtered first ([resolveModules]): sign-in only exists with a
/// server, backup only without one.
///
/// Tests pass their own [database], [connectivity] and [installedVersion] so
/// no platform plugin is touched.
Future<List<FeatureModule>> configureDependencies(
  AppConfig config,
  List<FeatureModule> allModules, {
  AppDatabase? database,
  ConnectivityMonitor? connectivity,
  AppVersion? installedVersion,
}) async {
  final modules = resolveModules(allModules, config.dataMode);

  _registerCore(config, database, connectivity);
  if (config.dataMode.needsServer) _registerNetwork(config);
  _registerChangeTracking(config, modules);
  _registerRemoteConfig(config);
  di.registerSingleton<AppVersion>(
    installedVersion ??
        AppVersion.parse((await PackageInfo.fromPlatform()).version),
  );

  for (final module in modules) {
    module.register(di, config);
  }
  di
    ..registerSingleton(collectSettingsSections(modules, di))
    ..registerLazySingleton<GoRouter>(() => buildRouter(di, modules));

  // Fast, local start-up work only — the first frame waits for it.
  await di<RemoteConfigService>().load();
  for (final module in modules) {
    await module.initialize(di);
  }

  // Network work happens in the background, never blocking the UI.
  unawaited(di<RemoteConfigService>().refresh());
  if (config.dataMode.usesOutbox) _startSync(config);

  return modules;
}

void _registerCore(
  AppConfig config,
  AppDatabase? database,
  ConnectivityMonitor? connectivity,
) {
  final logger = ConsoleLogger(
    minLevel: config.isProduction ? LogLevel.warning : LogLevel.debug,
  );
  di
    ..registerSingleton(config)
    ..registerSingleton<AppLogger>(logger)
    ..registerSingleton<Clock>(const SystemClock())
    ..registerSingleton<IdGenerator>(const UuidV7Generator())
    // Swap for a Firebase / PostHog adapter; screens never change.
    ..registerSingleton<Analytics>(
      config.isProduction ? const NoopAnalytics() : LoggingAnalytics(logger),
    )
    ..registerSingleton<ConnectivityMonitor>(
      connectivity ??
          (config.dataMode.needsServer
              ? ConnectivityPlusMonitor()
              : const AlwaysOnline()),
    )
    ..registerLazySingleton<PreferencesStore>(SharedPreferencesStore.new)
    ..registerLazySingleton<AppDatabase>(
      () => database ?? AppDatabase(openAppDatabase('app')),
      dispose: (db) => db.close(),
    );
}

void _registerNetwork(AppConfig config) {
  final expiry = SessionExpiry();
  di
    ..registerSingleton(expiry, dispose: (e) => e.dispose())
    ..registerLazySingleton<TokenStore>(SecureTokenStore.new)
    ..registerLazySingleton(
      () => ApiClient.create(
        baseUrl: config.apiBaseUrl!,
        tokens: di(),
        // Any 401 anywhere → the auth feature signs the user out.
        onUnauthorized: expiry.notify,
      ),
    );
}

/// Offline: changes are not recorded. Hybrid: they go to the outbox and the
/// sync engine pushes them. Online: repositories write to the server directly.
void _registerChangeTracking(AppConfig config, List<FeatureModule> modules) {
  if (!config.dataMode.usesOutbox) {
    di.registerSingleton<ChangeRecorder>(const ChangeRecorder.none());
    return;
  }

  di
    ..registerLazySingleton<OutboxStore>(
      () => DriftOutboxStore(di<AppDatabase>()),
    )
    ..registerLazySingleton<ChangeRecorder>(
      () => OutboxChangeRecorder(outbox: di(), ids: di(), clock: di()),
    )
    ..registerLazySingleton<SyncEngine>(
      () => SyncEngine(
        outbox: di(),
        cursors: DriftCursorStore(di<AppDatabase>()),
        transport: HttpSyncTransport(di()),
        adapters: [for (final module in modules) ...module.syncAdapters(di)],
        clock: di(),
        logger: di(),
      ),
      dispose: (engine) => engine.dispose(),
    )
    ..registerLazySingleton<SyncRequester>(di.call<SyncEngine>);
}

/// Offline apps have no server to ask, so they run on the defaults.
void _registerRemoteConfig(AppConfig config) => di.registerLazySingleton(
  () => RemoteConfigService(
    source: config.dataMode.needsServer
        ? HttpRemoteConfigSource(di())
        : const StaticRemoteConfigSource(),
    cache: di(),
    logger: di(),
  ),
  dispose: (service) => service.dispose(),
);

/// Hybrid: sync on a timer, right now, and every time the device comes back
/// online — so edits made in a tunnel reach the server on the way out.
void _startSync(AppConfig config) => di<SyncEngine>()
  ..startAutoSync(config.syncInterval)
  ..syncOnReconnect(di<ConnectivityMonitor>().watchOnline())
  ..requestSync();
