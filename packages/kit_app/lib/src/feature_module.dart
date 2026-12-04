import 'dart:async';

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

/// A block of tiles a module adds to the Settings screen (account, backup…).
/// Lower [order] comes first. Settings never imports the module that owns it.
@immutable
class SettingsSection {
  const new({required this.title, required this.order, required this.builder});

  /// Heading above the block, resolved at build time so it can be translated.
  final String Function(BuildContext context) title;
  final int order;
  final WidgetBuilder builder;
}

/// The modules active for this build, in order. Registered by the
/// composition root.
@immutable
class ActiveModules {
  const new(this.all);

  final List<FeatureModule> all;

  /// [child] wrapped by every module's [FeatureModule.wrapApp].
  Widget wrap(GetIt di, Widget child) =>
      all.reversed.fold(child, (inner, module) => module.wrapApp(di, inner));
}

/// Every [SettingsSection] of the active modules, sorted. Registered by the
/// composition root so the Settings page can show them.
@immutable
class SettingsSections {
  const new(this.all);

  final List<SettingsSection> all;
}

/// Decides where a navigation should really go. Return `null` to allow it.
typedef ModuleRedirect = FutureOr<String?> Function(
  BuildContext context,
  GoRouterState state,
);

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

  /// Modes this feature *can* run in. Startup fails fast if the app's mode is
  /// not supported, instead of crashing later on a missing server.
  Set<DataMode> get supportedModes => DataMode.values.toSet();

  /// Whether this feature is switched on for [mode]. Disabled modules are
  /// skipped entirely — e.g. sign-in only exists when there is a server,
  /// backup only when there is no server.
  bool enabledIn(DataMode mode) => true;

  /// Registers repositories, data sources and blocs in [di].
  void register(GetIt di, AppConfig config);

  /// Runs once after every module is registered, before the first frame
  /// (restore a session, load cached state). Keep it fast — no network waits.
  Future<void> initialize(GetIt di) async {}

  /// Pages reachable outside the bottom navigation (full-screen editors,
  /// details, sign-in). Use absolute paths.
  List<RouteBase> routes(GetIt di) => const [];

  /// When set, the feature gets a bottom-navigation tab whose root route is
  /// [shellRoutes].
  ShellDestination? get destination => null;

  /// Routes shown inside this feature's tab. The first route's path must
  /// equal [ShellDestination.path].
  List<RouteBase> shellRoutes(GetIt di) => const [];

  /// Guards navigation (sign-in required, onboarding first…). Redirects of
  /// all modules run in module order; the first non-null answer wins.
  /// Answer with the current location to keep the user there and stop the
  /// guards after this one.
  ModuleRedirect? redirect(GetIt di) => null;

  /// Emits when [redirect]'s answer may have changed (signed out, onboarding
  /// finished), so the router re-evaluates the current page.
  Stream<Object?>? routerRefresh(GetIt di) => null;

  /// Tiles this module adds to the Settings screen.
  List<SettingsSection> settingsSections(GetIt di) => const [];

  /// Wraps the whole app, below `MaterialApp` and above every page — for
  /// things that cover any screen (a lock screen, a global overlay).
  /// Wrappers apply in module order; the first module ends up outermost.
  Widget wrapApp(GetIt di, Widget child) => child;

  /// Adapters for entities this feature syncs (hybrid mode only).
  List<SyncAdapter> syncAdapters(GetIt di) => const [];
}

/// The modules that are active for [mode], in order.
///
/// Throws if an enabled module does not support the mode — a configuration
/// mistake that should never reach users.
List<FeatureModule> resolveModules(List<FeatureModule> modules, DataMode mode) {
  final enabled = modules.where((m) => m.enabledIn(mode)).toList();
  final unsupported = enabled.where((m) => !m.supportedModes.contains(mode));
  if (unsupported.isNotEmpty) {
    throw StateError(
      'Modules ${unsupported.map((m) => m.name).join(', ')} '
      'do not support data mode "${mode.name}".',
    );
  }
  return enabled;
}

/// Every settings section of [modules], sorted by [SettingsSection.order].
SettingsSections collectSettingsSections(
  List<FeatureModule> modules,
  GetIt di,
) => SettingsSections(
  [for (final module in modules) ...module.settingsSections(di)]
    ..sort((a, b) => a.order.compareTo(b.order)),
);
