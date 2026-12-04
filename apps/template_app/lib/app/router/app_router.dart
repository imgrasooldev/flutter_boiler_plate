import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import 'home_shell.dart';

/// Builds navigation from the modules:
///
/// * every module with a destination becomes a tab (each keeps its own back
///   stack); every other route is a full-screen page on top;
/// * module guards run in module order — onboarding, then sign-in — and the
///   first one that answers decides. A guard that answers with the current
///   page means "stay here": later guards do not run (onboarding uses this
///   so sign-in does not pull people off the welcome page);
/// * `/` always means "the first tab", so guards can send people home
///   without knowing which feature that is.
GoRouter buildRouter(GetIt di, List<FeatureModule> modules) {
  final tabs = modules.where((m) => m.destination != null).toList();
  assert(tabs.isNotEmpty, 'At least one module must provide a destination.');
  final home = tabs.first.destination!.path;

  final guards = [for (final module in modules) ?module.redirect(di)];
  final refresh = [for (final module in modules) ?module.routerRefresh(di)];

  return GoRouter(
    initialLocation: home,
    observers: [AnalyticsRouteObserver(di<Analytics>())],
    refreshListenable: refresh.isEmpty ? null : RouterRefresh(refresh),
    redirect: (context, state) async {
      for (final guard in guards) {
        if (await guard(context, state) case final target?) {
          return target == state.uri.toString() ? null : target;
        }
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => home),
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
