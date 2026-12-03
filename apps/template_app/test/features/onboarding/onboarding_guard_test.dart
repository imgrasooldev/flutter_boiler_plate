import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template_app/app/router/app_router.dart';
import 'package:template_app/features/onboarding/onboarding_module.dart';
import 'package:template_app/l10n/l10n.dart';

/// A one-tab app, to see where the guard sends people.
class _HomeModule extends FeatureModule {
  const new();

  @override
  String get name => 'home';

  @override
  void register(GetIt di, AppConfig config) {}

  @override
  ShellDestination get destination => ShellDestination(
    path: '/home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: (_) => 'Home',
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(path: '/home', builder: (_, _) => const Text('home page')),
  ];
}

void main() {
  late GetIt di;
  late InMemoryPreferencesStore prefs;
  const modules = <FeatureModule>[OnboardingModule(), _HomeModule()];
  const config = AppConfig(
    appName: 'Test',
    environment: AppEnvironment.development,
    dataMode: DataMode.offline,
  );

  setUp(() {
    di = GetIt.asNewInstance();
    prefs = InMemoryPreferencesStore();
    di
      ..registerSingleton<PreferencesStore>(prefs)
      ..registerSingleton<Analytics>(const NoopAnalytics());
    for (final module in modules) {
      module.register(di, config);
    }
  });

  Future<void> pumpRouter(WidgetTester tester) async {
    for (final module in modules) {
      await module.initialize(di);
    }
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: buildRouter(di, modules),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('first launch shows onboarding, Skip goes home for good', (
    tester,
  ) async {
    await pumpRouter(tester);
    expect(find.text('Fast and simple'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('home page'), findsOneWidget);
    expect(await prefs.getBool('onboarding.completed'), isTrue);
  });

  testWidgets('returning users go straight home', (tester) async {
    await prefs.setBool('onboarding.completed', value: true);
    await pumpRouter(tester);

    expect(find.text('home page'), findsOneWidget);
  });
}
