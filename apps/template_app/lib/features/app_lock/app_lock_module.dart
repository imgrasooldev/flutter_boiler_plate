import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'presentation/app_lock_cubit.dart';
import 'presentation/app_lock_gate.dart';
import 'presentation/app_lock_section.dart';

/// Optional fingerprint / face / PIN lock for the whole app. Local only, so
/// it works in every data mode. Off until the user switches it on.
///
/// The check itself is the app-wide `UserVerifier` (registered in
/// `injector.dart`), so other features can ask for it too — see
/// `confirmIdentity`.
class AppLockModule extends FeatureModule {
  const new();

  @override
  String get name => 'app_lock';

  @override
  void register(GetIt di, AppConfig config) => di.registerLazySingleton(
    () => AppLockCubit(verifier: di(), prefs: di(), clock: di()),
    dispose: (cubit) => cubit.close(),
  );

  @override
  Future<void> initialize(GetIt di) => di<AppLockCubit>().load();

  @override
  Widget wrapApp(GetIt di, Widget child) => BlocProvider.value(
    value: di<AppLockCubit>(),
    child: AppLockGate(child: child),
  );

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.settingsSecurity,
      order: 10,
      builder: (_) => BlocProvider.value(
        value: di<AppLockCubit>(),
        child: const AppLockSection(),
      ),
    ),
  ];
}
