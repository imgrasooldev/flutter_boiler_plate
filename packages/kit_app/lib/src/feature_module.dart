import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';

/// A tab in the app's bottom navigation, contributed by a module.
@immutable
class ShellDestination {
  const new({
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  /// Route path of the tab's root page, e.g. `/notes`.
  final String path;
  final IconData icon;
  final IconData selectedIcon;

  /// Resolved at build time so it can be translated.
  final String Function(BuildContext context) label;
}

/// A self-contained feature: it registers its own dependencies, routes and
/// sync adapters. The app is just a list of modules.
///
/// ```dart
/// final modules = <FeatureModule>[NotesModule(), SettingsModule()];
/// ```
///
/// Removing a feature = removing one line. Nothing else in the app refers to
/// a feature's internals.
abstract class FeatureModule {
  const new();

  /// Unique, stable name — used in logs and feature flags.
  String get name;

  /// Modes this feature can run in. Startup fails fast if the app's mode is
  /// not supported, instead of crashing later on a missing server.
  Set<DataMode> get supportedModes => DataMode.values.toSet();

  /// Registers repositories, data sources and blocs in [di].
  void register(GetIt di, AppConfig config);

  /// Pages reachable outside the bottom navigation (full-screen editors,
  /// details). Use absolute paths.
  List<RouteBase> routes(GetIt di) => const [];

  /// When set, the feature gets a bottom-navigation tab whose root route is
  /// [shellRoutes].
  ShellDestination? get destination => null;

  /// Routes shown inside this feature's tab. The first route's path must
  /// equal [ShellDestination.path].
  List<RouteBase> shellRoutes(GetIt di) => const [];

  /// Adapters for entities this feature syncs (hybrid mode only).
  List<SyncAdapter> syncAdapters(GetIt di) => const [];
}

/// Checks module/mode compatibility. Call once at startup.
void assertModulesSupport(List<FeatureModule> modules, DataMode mode) {
  final unsupported = modules.where((m) => !m.supportedModes.contains(mode));
  if (unsupported.isNotEmpty) {
    throw StateError(
      'Modules ${unsupported.map((m) => m.name).join(', ')} '
      'do not support data mode "${mode.name}".',
    );
  }
}
