import 'dart:async';

import '../analytics/analytics.dart';
import '../crash/crash_reporter.dart';
import '../storage/preferences_store.dart';

/// What the user agreed to share. Opt-in: nothing is sent until they say
/// yes (GDPR, Play "Data safety", App Store privacy labels).
class PrivacyConsent {
  new(this._prefs);

  static const _analyticsKey = 'privacy.analytics';
  static const _crashKey = 'privacy.crash_reports';

  final PreferencesStore _prefs;
  final _changes = StreamController<void>.broadcast();

  bool _analytics = false;
  bool _crashReports = false;

  bool get analytics => _analytics;
  bool get crashReports => _crashReports;

  /// Fires after every change.
  Stream<void> get changes => _changes.stream;

  Future<void> load() async {
    _analytics = await _prefs.getBool(_analyticsKey) ?? false;
    _crashReports = await _prefs.getBool(_crashKey) ?? false;
  }

  Future<void> setAnalytics({required bool value}) async {
    await _prefs.setBool(_analyticsKey, value: value);
    _analytics = value;
    _changes.add(null);
  }

  Future<void> setCrashReports({required bool value}) async {
    await _prefs.setBool(_crashKey, value: value);
    _crashReports = value;
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}

/// Passes events on only while the user allows analytics.
class ConsentAnalytics implements Analytics {
  const new(this._inner, this._consent);

  final Analytics _inner;
  final PrivacyConsent _consent;

  @override
  void logEvent(String name, [Map<String, Object?> parameters = const {}]) {
    if (_consent.analytics) _inner.logEvent(name, parameters);
  }

  @override
  void logScreen(String screenName) {
    if (_consent.analytics) _inner.logScreen(screenName);
  }

  @override
  void setUserId(String? id) {
    if (_consent.analytics) _inner.setUserId(id);
  }
}

/// Passes reports on only while the user allows crash reports.
class ConsentCrashReporter implements CrashReporter {
  const new(this._inner, this._consent);

  final CrashReporter _inner;
  final PrivacyConsent _consent;

  @override
  Future<void> record(
    Object error,
    StackTrace stackTrace, {
    bool fatal = false,
  }) async {
    if (_consent.crashReports) {
      await _inner.record(error, stackTrace, fatal: fatal);
    }
  }

  @override
  Future<void> setUser(String? id) async {
    if (_consent.crashReports) await _inner.setUser(id);
  }

  @override
  void breadcrumb(String message) {
    if (_consent.crashReports) _inner.breadcrumb(message);
  }
}
