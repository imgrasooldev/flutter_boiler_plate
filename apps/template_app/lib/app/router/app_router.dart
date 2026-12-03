import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';

import 'home_shell.dart';

/// Builds navigation from the modules: every module with a destination
/// becomes a tab (each tab keeps its own back stack), every other route is
/// a full-screen page on top.
GoRouter buildRouter(GetIt di, List<FeatureModule> modules) {
  final tabs = modules.where((m) => m.destination != null).toList();
  assert(tabs.isNotEmpty, 'At least one module must provide a destination.');

  return GoRouter(
    initialLocation: tabs.first.destination!.path,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(
          shell: shell,
          destinations: [for (final tab in tabs) tab.destination!],
        ),
        branches: [
          for (final tab in tabs)
            StatefulShellBranch(routes: tab.shellRoutes(di)),
        ],
      ),
      for (final module in modules) ...module.routes(di),
    ],
  );
}
