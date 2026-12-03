# kit_app

How an app is assembled from features.

## FeatureModule

```dart
class NotesModule extends FeatureModule {
  const new();

  @override String get name => 'notes';

  @override
  void register(GetIt di, AppConfig config) { /* repositories, blocs */ }

  @override
  ShellDestination get destination => ShellDestination(
    path: '/notes', icon: Icons.sticky_note_2_outlined, selectedIcon: Icons.sticky_note_2,
    label: (context) => context.l10n.navNotes,
  );

  @override List<RouteBase> shellRoutes(GetIt di) => [ /* tab routes */ ];
  @override List<RouteBase> routes(GetIt di) => [ /* full-screen routes */ ];
  @override List<SyncAdapter> syncAdapters(GetIt di) => [ /* hybrid only */ ];
}
```

Optional hooks: `enabledIn(mode)` (switch the module on per data mode),
`initialize`, `redirect` (route guard), `routerRefresh` and
`settingsSections`. See [App services](../../docs/app-services.md).

`resolveModules(modules, mode)` keeps the enabled modules and fails at
startup if one of them does not support the configured `DataMode`.

Also here: `ConnectivityPlusMonitor`, `AnalyticsRouteObserver`,
`RouterRefresh`.

## bootstrap

```dart
Future<void> main() => bootstrap(
  logger: const ConsoleLogger(),
  reportError: sentry.captureException,      // optional
  setUp: () => configureDependencies(config, appModules),
  builder: () => const App(),
);
```

Catches Flutter framework errors, uncaught async errors and bloc errors, and
installs `AppBlocObserver`.
