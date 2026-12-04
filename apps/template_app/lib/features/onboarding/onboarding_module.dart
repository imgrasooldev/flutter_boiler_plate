import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import 'data/onboarding_repository.dart';
import 'presentation/onboarding_page.dart';

/// Welcome screens shown once, before anything else (even sign-in).
///
/// Put it *first* in `appModules`: route guards run in module order.
class OnboardingModule extends FeatureModule {
  const new();

  static const path = '/welcome';

  @override
  String get name => 'onboarding';

  @override
  void register(GetIt di, AppConfig config) => di.registerLazySingleton(
    () => OnboardingRepository(di()),
    dispose: (repo) => repo.dispose(),
  );

  @override
  Future<void> initialize(GetIt di) => di<OnboardingRepository>().load();

  @override
  List<RouteBase> routes(GetIt di) => [
    GoRoute(
      path: path,
      name: 'onboarding',
      builder: (context, state) =>
          OnboardingPage(onDone: di<OnboardingRepository>().complete),
    ),
  ];

  @override
  ModuleRedirect redirect(GetIt di) => (context, state) {
    final done = di<OnboardingRepository>().isCompleted;
    // Not done: always answer, even on the page itself — answering with the
    // current page means "stay", so the sign-in guard waits its turn.
    if (!done) return path;
    if (state.matchedLocation == path) return '/';
    return null;
  };

  @override
  Stream<Object?> routerRefresh(GetIt di) => di<OnboardingRepository>().watch();
}
