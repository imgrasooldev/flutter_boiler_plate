import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';
import 'package:kit_network/kit_network.dart';
import 'package:kit_sync/kit_sync.dart';

import '../database/app_database.dart';
import '../router/app_router.dart';

/// The service locator. Only the composition root (this folder) and module
/// files call it; pages and blocs receive everything through constructors.
final GetIt di = GetIt.instance;

/// Wires the app for its [AppConfig.dataMode]:
///
/// | Registered             | offline | online | hybrid |
/// |------------------------|:-------:|:------:|:------:|
/// | Database, prefs, clock |    ✓    |   ✓    |   ✓    |
/// | ApiClient, TokenStore  |         |   ✓    |   ✓    |
/// | Outbox, SyncEngine     |         |        |   ✓    |
Future<void> configureDependencies(
  AppConfig config,
  List<FeatureModule> modules, {
  AppDatabase? database,
}) async {
  assertModulesSupport(modules, config.dataMode);

  _registerCore(config, database);
  if (config.dataMode.needsServer) _registerNetwork(config);
  _registerChangeTracking(config, modules);

  for (final module in modules) {
    module.register(di, config);
  }

  di.registerLazySingleton<GoRouter>(() => buildRouter(di, modules));

  if (config.dataMode.usesOutbox) {
    di<SyncEngine>()
      ..startAutoSync(config.syncInterval)
      ..requestSync();
  }
}

void _registerCore(AppConfig config, AppDatabase? database) {
  di
    ..registerSingleton(config)
    ..registerSingleton<AppLogger>(
      ConsoleLogger(
        minLevel: config.isProduction ? LogLevel.warning : LogLevel.debug,
      ),
    )
    ..registerSingleton<Clock>(const SystemClock())
    ..registerSingleton<IdGenerator>(const UuidV7Generator())
    ..registerLazySingleton<PreferencesStore>(SharedPreferencesStore.new)
    ..registerLazySingleton<AppDatabase>(
      () => database ?? AppDatabase(openAppDatabase('app')),
      dispose: (db) => db.close(),
    );
}

void _registerNetwork(AppConfig config) {
  di
    ..registerLazySingleton<TokenStore>(SecureTokenStore.new)
    ..registerLazySingleton(
      () => ApiClient.create(baseUrl: config.apiBaseUrl!, tokens: di()),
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
