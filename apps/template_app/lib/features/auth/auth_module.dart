import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';

import '../../app/database/app_database.dart';
import '../../l10n/l10n.dart';
import 'data/auth_repository.dart';
import 'domain/auth_state.dart';
import 'presentation/account_section.dart';
import 'presentation/login_cubit.dart';
import 'presentation/login_page.dart';

/// Sign-in, sign-out and the route guard.
///
/// Only exists when there is a server: an offline app has nobody to sign in
/// to, so in offline mode this module is skipped entirely — no login page,
/// no guard, no account tile.
class AuthModule extends FeatureModule {
  const new();

  static const loginPath = '/login';

  @override
  String get name => 'auth';

  @override
  bool enabledIn(DataMode mode) => mode.needsServer;

  @override
  void register(GetIt di, AppConfig config) {
    di
      ..registerLazySingleton(
        () => AuthRepository(
          api: di(),
          tokens: di(),
          prefs: di(),
          expiry: di(),
          deviceName: config.appName,
          clearLocalData: () => wipeDatabase(di<AppDatabase>()),
        ),
        dispose: (auth) => auth.dispose(),
      )
      ..registerFactory(() => LoginCubit(di()));
  }

  @override
  Future<void> initialize(GetIt di) async {
    final auth = di<AuthRepository>();
    await auth.restore();
    unawaited(auth.refreshProfile());
  }

  @override
  List<RouteBase> routes(GetIt di) => [
    GoRoute(
      path: loginPath,
      name: 'login',
      builder: (context, state) => BlocProvider(
        create: (_) => di<LoginCubit>(),
        child: const LoginPage(),
      ),
    ),
  ];

  /// Signed out → everything goes to the login page (remembering where the
  /// user wanted to go). Signed in → the login page sends them on.
  @override
  ModuleRedirect redirect(GetIt di) => (context, state) {
    final signedIn = di<AuthRepository>().state is SignedIn;
    final atLogin = state.matchedLocation == loginPath;

    if (!signedIn && !atLogin) {
      return Uri(
        path: loginPath,
        queryParameters: {'from': state.uri.toString()},
      ).toString();
    }
    if (signedIn && atLogin) return state.uri.queryParameters['from'] ?? '/';
    return null;
  };

  @override
  Stream<Object?> routerRefresh(GetIt di) => di<AuthRepository>().watch();

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.settingsAccount,
      order: 0,
      builder: (_) => AccountSection(
        auth: di(),
        verifier: di.isRegistered<UserVerifier>() ? di() : null,
      ),
    ),
  ];
}
