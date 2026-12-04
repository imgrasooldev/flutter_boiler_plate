import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template_app/app/app.dart';
import 'package:template_app/app/app_modules.dart';
import 'package:template_app/app/database/app_database.dart';
import 'package:template_app/app/di/injector.dart';

/// The whole app, wired exactly like `main.dart` (real DI, router, guards,
/// database) — only the platform plugins are swapped for in-memory ones.
/// Lets real database work finish between frames. `pumpAndSettle` alone
/// would wait forever on the save button's spinner.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  tearDown(() => di.reset(dispose: false));

  testWidgets('offline app: welcome → first note', (tester) async {
    await tester.runAsync(
      () => configureDependencies(
        const AppConfig(
          appName: 'Test',
          environment: AppEnvironment.development,
          dataMode: DataMode.offline,
        ),
        appModules,
        database: AppDatabase(NativeDatabase.memory()),
        preferences: InMemoryPreferencesStore(),
        notifier: FakeNotifier(),
        installedVersion: const AppVersion(1, 0, 0),
      ),
    );

    await tester.pumpWidget(const App());
    await settle(tester);
    expect(find.text('Fast and simple'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Groceries');
    await tester.tap(find.text('Save'));
    await settle(tester);

    expect(find.text('Groceries'), findsOneWidget);

    // Unmount and close the database so drift's stream timers finish.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() => di<AppDatabase>().close());
  });

  testWidgets('hybrid app on the mock server: sign in → note → synced', (
    tester,
  ) async {
    await tester.runAsync(
      () => configureDependencies(
        const AppConfig(
          appName: 'Test',
          environment: AppEnvironment.development,
          dataMode: DataMode.hybrid,
          apiBaseUrl: AppConfig.mockBaseUrl,
          useMockServer: true,
        ),
        appModules,
        database: AppDatabase(NativeDatabase.memory()),
        preferences: InMemoryPreferencesStore(),
        connectivity: const AlwaysOnline(),
        notifier: FakeNotifier(),
        tokens: InMemoryTokenStore(),
        installedVersion: const AppVersion(1, 0, 0),
      ),
    );
    final server = di<MockBackend>()..latency = Duration.zero;

    await tester.pumpWidget(const App());
    await settle(tester);
    await tester.tap(find.text('Skip'));
    await settle(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'sara@example.com',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'x');
    await tester.tap(find.text('Sign in').last);
    await settle(tester);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Groceries');
    await tester.tap(find.text('Save'));
    await settle(tester);
    await tester.runAsync(() => di<SyncEngine>().sync());

    expect(server.records('notes').single['title'], 'Groceries');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(() async {
      await di<SyncEngine>().dispose();
      await di<AppDatabase>().close();
    });
  });
}
