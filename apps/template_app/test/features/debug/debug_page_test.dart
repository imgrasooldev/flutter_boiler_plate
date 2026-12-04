import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template_app/features/debug/presentation/debug_page.dart';
import 'package:template_app/features/debug/presentation/network_log_page.dart';

import '../../helpers/pump_app.dart';

class _RecordingCrashReporter implements CrashReporter {
  final errors = <Object>[];

  @override
  Future<void> record(
    Object error,
    StackTrace stackTrace, {
    bool fatal = false,
  }) async => errors.add(error);

  @override
  Future<void> setUser(String? id) async {}

  @override
  void breadcrumb(String message) {}
}

void main() {
  const hybrid = AppConfig(
    appName: 'Test',
    environment: AppEnvironment.development,
    dataMode: DataMode.hybrid,
    apiBaseUrl: 'https://api.example.com',
  );

  late InMemoryPreferencesStore prefs;
  late MockBackend mock;
  late NetworkLog log;
  late _RecordingCrashReporter crashes;
  late FakeNotifier notifier;
  var cleared = false;

  setUp(() {
    prefs = InMemoryPreferencesStore();
    mock = MockBackend(latency: Duration.zero);
    log = NetworkLog();
    crashes = _RecordingCrashReporter();
    notifier = FakeNotifier();
    cleared = false;
  });

  Future<void> pumpMenu(WidgetTester tester, {AppConfig config = hybrid}) =>
      tester.pumpApp(
        DebugPage(
          config: config,
          version: const AppVersion(1, 2, 3),
          prefs: prefs,
          remoteConfig: RemoteConfigService(
            source: const StaticRemoteConfigSource(),
            cache: prefs,
            defaults: const RemoteConfig(flags: {'new_editor': true}),
          ),
          notifier: notifier,
          crashReporter: crashes,
          networkLog: log,
          mockServer: config.dataMode.needsServer ? mock : null,
          onClearMockServer: () async => cleared = true,
        ),
      );

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('shows build facts and remote-config flags', (tester) async {
    await pumpMenu(tester);
    await tester.pumpAndSettle();

    expect(find.text('hybrid'), findsOneWidget);
    expect(find.text('https://api.example.com'), findsWidgets);
    expect(find.text('1.2.3'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('new_editor'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('new_editor'), findsOneWidget);
  });

  testWidgets('saves a server override for the next start', (tester) async {
    await pumpMenu(tester);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'API base URL'),
      'http://10.0.2.2:8000',
    );
    final mockSwitch = find.widgetWithText(SwitchListTile, 'Mock server');
    await tester.ensureVisible(mockSwitch);
    await tester.pumpAndSettle();
    await tester.tap(mockSwitch);
    await tester.pump();
    await tapText(tester, 'Save');

    final saved = await ServerOverride.load(prefs);
    expect(saved.baseUrl, 'http://10.0.2.2:8000');
    expect(saved.useMockServer, isTrue);
    expect(find.text('Saved. Restart the app to apply.'), findsOneWidget);

    await tapText(tester, 'Reset');
    expect((await ServerOverride.load(prefs)).isEmpty, isTrue);
  });

  testWidgets('makes the mock server slow or flaky and clears it', (
    tester,
  ) async {
    await pumpMenu(tester);
    await tester.pumpAndSettle();

    await tapText(tester, 'Slow network (2 s)');
    expect(mock.latency, const Duration(seconds: 2));

    await tapText(tester, 'Flaky network (30% fail)');
    expect(mock.failureRate, greaterThan(0));

    await tapText(tester, 'Clear mock server data');
    expect(cleared, isTrue);
  });

  testWidgets('offline apps have no server section', (tester) async {
    await pumpMenu(
      tester,
      config: const AppConfig(
        appName: 'Test',
        environment: AppEnvironment.development,
        dataMode: DataMode.offline,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('API base URL'), findsOneWidget); // the build fact only
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Slow network (2 s)'), findsNothing);
  });

  testWidgets('test tools send a notification and a crash report', (
    tester,
  ) async {
    await pumpMenu(tester);
    await tester.pumpAndSettle();

    await tapText(tester, 'Show a test notification');
    expect(notifier.shown, contains(9999));

    await tapText(tester, 'Send a test crash report');
    expect(crashes.errors.single, isA<StateError>());
  });

  testWidgets('network log lists requests newest first and clears', (
    tester,
  ) async {
    final started = DateTime.utc(2026, 12, 5, 10);
    log
      ..add(
        NetworkLogEntry(
          method: 'GET',
          url: '/v1/notes',
          startedAt: started,
          duration: const Duration(milliseconds: 120),
          status: 200,
        ),
      )
      ..add(
        NetworkLogEntry(
          method: 'POST',
          url: '/v1/sync/push',
          startedAt: started,
          duration: const Duration(seconds: 20),
          error: 'connectionTimeout',
        ),
      );

    await tester.pumpApp(NetworkLogPage(log: log));
    await tester.pumpAndSettle();

    final titles = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((tile) => (tile.title! as Text).data)
        .toList();
    expect(titles, ['POST /v1/sync/push', 'GET /v1/notes']);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('No requests yet'), findsOneWidget);
  });
}
