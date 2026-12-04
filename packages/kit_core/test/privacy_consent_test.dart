import 'package:kit_core/kit_core.dart';
import 'package:test/test.dart';

class _RecordingAnalytics implements Analytics {
  final events = <String>[];

  @override
  void logEvent(String name, [Map<String, Object?> parameters = const {}]) =>
      events.add(name);

  @override
  void logScreen(String screenName) => events.add('screen:$screenName');

  @override
  void setUserId(String? id) => events.add('user:$id');
}

class _RecordingCrashes implements CrashReporter {
  final reports = <Object>[];

  @override
  Future<void> record(
    Object error,
    StackTrace stackTrace, {
    bool fatal = false,
  }) async => reports.add(error);

  @override
  Future<void> setUser(String? id) async {}

  @override
  void breadcrumb(String message) {}
}

void main() {
  late InMemoryPreferencesStore prefs;
  late PrivacyConsent consent;

  setUp(() {
    prefs = InMemoryPreferencesStore();
    consent = PrivacyConsent(prefs);
  });
  tearDown(() => consent.dispose());

  test('nothing is shared until the user opts in', () async {
    await consent.load();
    final analytics = _RecordingAnalytics();
    final crashes = _RecordingCrashes();

    ConsentAnalytics(analytics, consent).logEvent('opened');
    await ConsentCrashReporter(crashes, consent).record('boom', .empty);

    expect(analytics.events, isEmpty);
    expect(crashes.reports, isEmpty);
  });

  test('opting in passes events on; opting out stops them', () async {
    await consent.load();
    final analytics = _RecordingAnalytics();
    final tracked = ConsentAnalytics(analytics, consent);

    await consent.setAnalytics(value: true);
    tracked.logScreen('home');
    await consent.setAnalytics(value: false);
    tracked.logScreen('settings');

    expect(analytics.events, ['screen:home']);
  });

  test('choices survive a restart and announce changes', () async {
    final changed = expectLater(consent.changes, emits(null));
    await consent.setCrashReports(value: true);
    await changed;

    final restarted = PrivacyConsent(prefs);
    addTearDown(restarted.dispose);
    await restarted.load();
    expect(restarted.crashReports, isTrue);
    expect(restarted.analytics, isFalse);
  });
}
