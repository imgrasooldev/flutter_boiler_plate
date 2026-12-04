import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';
import 'package:kit_network/kit_network.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../database/app_database.dart';
import '../mock/mock_server.dart';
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
/// | Local notifications            |       ✓       |    ✓    |    ✓    |
/// | Push messaging (adapter)       |               |    ✓    |    ✓    |
/// | ApiClient, tokens, session     |               |    ✓    |    ✓    |
/// | Outbox, SyncEngine             |               |         |    ✓    |
///
/// Modules are filtered first ([resolveModules]): sign-in only exists with a
/// server, backup only without one.
///
/// Tests pass their own [database], [preferences], [connectivity],
/// [notifier], [tokens], [userVerifier] and [installedVersion] so no
/// platform plugin is touched.
/// A [background] run (see `background_sync.dart`) wires the same graph but
/// starts no timers, listeners or network refreshes.
Future<List<FeatureModule>> configureDependencies(
  AppConfig envConfig,
  List<FeatureModule> allModules, {
  AppDatabase? database,
  PreferencesStore? preferences,
  ConnectivityMonitor? connectivity,
  Notifier? notifier,
  TokenStore? tokens,
  UserVerifier? userVerifier,
  CrashReporter? crashReporter,
  AppVersion? installedVersion,
  bool background = false,
}) async {
  final prefs = preferences ?? SharedPreferencesStore();
  // Debug menu → Server (development and staging builds only).
  final config = envConfig.isProduction
      ? envConfig
      : (await ServerOverride.load(prefs)).applyTo(envConfig);
  final modules = resolveModules(allModules, config.dataMode);

  final databaseKey = database == null && config.encryptDatabase && !kIsWeb
      ? await DatabaseKey.obtain()
      : null;
  _registerCore(config, database, databaseKey, prefs, connectivity);
  if (config.dataMode.needsServer) {
    if (config.useMockServer) {
      di.registerSingleton(await openMockBackend(prefs));
    }
    _registerNetwork(config, tokens);
  }
  _registerChangeTracking(config, modules);
  _registerRemoteConfig(config);
  di
    ..registerSingleton<Notifier>(notifier ?? await LocalNotifier.create())
    // Swap for an FCM / OneSignal adapter (docs/notifications.md).
    ..registerSingleton<PushMessaging>(const NoPushMessaging())
    // Fingerprint / face / screen lock: app lock, confirmIdentity().
    ..registerSingleton<UserVerifier>(userVerifier ?? LocalUserVerifier())
    // Sells nothing by default. Swap for an in_app_purchase adapter
    // (docs/billing.md) — purchases are verified by your server.
    ..registerSingleton<Billing>(const NoBilling())
    ..registerSingleton<CrashReporter>(
      ConsentCrashReporter(crashReporter ?? const NoopCrashReporter(), di()),
    )
    ..registerSingleton<AppVersion>(
      installedVersion ??
          AppVersion.parse((await PackageInfo.fromPlatform()).version),
    );

  for (final module in modules) {
    module.register(di, config);
  }
  di
    ..registerSingleton(ActiveModules(modules))
    ..registerSingleton(collectSettingsSections(modules, di))
    ..registerLazySingleton<GoRouter>(() => buildRouter(di, modules));

  // Fast, local start-up work only — the first frame waits for it.
  await di<PrivacyConsent>().load();
  await di<RemoteConfigService>().load();
  for (final module in modules) {
    await module.initialize(di);
  }

  if (background) return modules;

  // A notification whose payload is a route opens that page when tapped.
  di<Notifier>().taps.listen((payload) {
    if (payload != null && payload.startsWith('/')) di<GoRouter>().go(payload);
  });

  // Network work happens in the background, never blocking the UI.
  unawaited(di<RemoteConfigService>().refresh());
  if (config.dataMode.usesOutbox) _startSync(config);

  return modules;
}

void _registerCore(
  AppConfig config,
  AppDatabase? database,
  String? databaseKey,
  PreferencesStore preferences,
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
    ..registerLazySingleton(
      () => PrivacyConsent(di()),
      dispose: (consent) => consent.dispose(),
    )
    // Swap the inner one for a Firebase / PostHog adapter; screens never
    // change. Nothing is sent until the user opts in (Settings → Privacy).
    ..registerLazySingleton<Analytics>(
      () => ConsentAnalytics(
        config.isProduction ? const NoopAnalytics() : LoggingAnalytics(logger),
        di(),
      ),
    )
    ..registerSingleton<ConnectivityMonitor>(
      connectivity ??
          (config.dataMode.needsServer
              ? ConnectivityPlusMonitor()
              : const AlwaysOnline()),
    )
    ..registerSingleton<PreferencesStore>(preferences)
    ..registerLazySingleton<AppDatabase>(
      () =>
          database ??
          AppDatabase(openAppDatabase('app', encryptionKey: databaseKey)),
      dispose: (db) => db.close(),
    );
}

void _registerNetwork(AppConfig config, TokenStore? tokens) {
  final expiry = SessionExpiry();
  di
    ..registerSingleton(expiry, dispose: (e) => e.dispose())
    ..registerLazySingleton<TokenStore>(() => tokens ?? SecureTokenStore())
    ..registerLazySingleton(
      () => ApiClient.create(
        baseUrl: config.apiBaseUrl!,
        tokens: di(),
        // JWT backends: renew expired tokens silently. Only used when the
        // login answer contained a refresh_token (Sanctum sends none).
        refreshPath: '/v1/auth/refresh',
        // The language the user picked (set in app.dart), so the server can
        // answer validation messages and content in it.
        headers: () => {
          'Accept-Language': Intl.getCurrentLocale().replaceAll('_', '-'),
        },
        // Still 401 after that → the auth feature signs the user out.
        onUnauthorized: expiry.notify,
        // MOCK_SERVER: answers come from memory, nothing leaves the device.
        httpAdapter: di.isRegistered<MockBackend>() ? di<MockBackend>() : null,
        // Present only when the debug module is in the app.
        extraInterceptors: [
          if (di.isRegistered<NetworkLog>()) NetworkLogInterceptor(di()),
        ],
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
