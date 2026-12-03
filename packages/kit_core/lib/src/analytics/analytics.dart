import '../logging/app_logger.dart';

/// Product analytics behind one small interface. Swap in Firebase, PostHog or
/// Mixpanel by implementing it — features never import a vendor SDK.
///
/// Offline-mode apps keep [NoopAnalytics] (or [LoggingAnalytics] in debug):
/// no SDK, no network, no consent banner needed.
abstract interface class Analytics {
  /// `name` in snake_case, e.g. `note_saved`. Never put personal data in
  /// [parameters].
  void logEvent(String name, [Map<String, Object?> parameters = const {}]);

  void logScreen(String screenName);

  /// Anonymous user id after sign-in; `null` on sign-out.
  void setUserId(String? id);
}

/// Sends nothing.
class NoopAnalytics implements Analytics {
  const new();

  @override
  void logEvent(String name, [Map<String, Object?> parameters = const {}]) {}

  @override
  void logScreen(String screenName) {}

  @override
  void setUserId(String? id) {}
}

/// Writes events to the log — handy in development to see what would be sent.
class LoggingAnalytics implements Analytics {
  const new(this._logger);

  final AppLogger _logger;

  @override
  void logEvent(String name, [Map<String, Object?> parameters = const {}]) =>
      _logger.debug('analytics: $name $parameters');

  @override
  void logScreen(String screenName) =>
      _logger.debug('analytics: screen $screenName');

  @override
  void setUserId(String? id) => _logger.debug('analytics: user ${id ?? '-'}');
}
