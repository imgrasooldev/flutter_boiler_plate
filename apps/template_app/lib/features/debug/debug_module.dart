import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:kit_sync/kit_sync.dart';

import '../../app/mock/mock_server.dart';
import '../../l10n/l10n.dart';
import 'debug_routes.dart';
import 'presentation/debug_page.dart';
import 'presentation/debug_section.dart';
import 'presentation/network_log_page.dart';

/// Developer menu (Settings → Developer menu), for development and staging
/// builds:
///
/// * build facts (environment, data mode, server, version);
/// * switch server — another base URL or the mock server — without
///   rebuilding (applies on the next start);
/// * mock server: slow / flaky network, clear its data;
/// * network log (method, path, status, time — no bodies);
/// * sync status and "sync now" (hybrid);
/// * remote-config flags;
/// * test notification and test crash report.
///
/// `app_modules.dart` leaves it out of production builds, so none of this
/// code ships to users. Remove the line there to drop it everywhere.
class DebugModule extends FeatureModule {
  const new();

  @override
  String get name => 'debug';

  @override
  void register(GetIt di, AppConfig config) => di.registerSingleton<NetworkLog>(
    NetworkLog(),
    dispose: (log) => log.dispose(),
  );

  @override
  List<RouteBase> routes(GetIt di) => [
    GoRoute(
      path: DebugRoutes.menu,
      builder: (context, state) => DebugPage(
        config: di(),
        version: di(),
        prefs: di(),
        remoteConfig: di(),
        notifier: di(),
        crashReporter: di(),
        networkLog: di(),
        mockServer: di.isRegistered<MockBackend>() ? di() : null,
        onClearMockServer: di.isRegistered<MockBackend>()
            ? () => clearMockServer(di(), di())
            : null,
        sync: di.isRegistered<SyncEngine>() ? di() : null,
      ),
    ),
    GoRoute(
      path: DebugRoutes.network,
      builder: (context, state) => NetworkLogPage(log: di()),
    ),
  ];

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.debugMenu,
      order: 1000,
      builder: (_) => const DebugSection(),
    ),
  ];
}
