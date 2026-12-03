import 'dart:developer' as developer;

/// Severity of a log line.
enum LogLevel { debug, info, warning, error }

/// Minimal logging contract. Swap the implementation (console, file, Sentry)
/// without touching the code that logs.
abstract interface class AppLogger {
  void log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  });
}

/// Convenience methods, available on every [AppLogger].
extension AppLoggerX on AppLogger {
  void debug(String message) => log(LogLevel.debug, message);
  void info(String message) => log(LogLevel.info, message);
  void warning(String message, {Object? error}) =>
      log(LogLevel.warning, message, error: error);
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      log(LogLevel.error, message, error: error, stackTrace: stackTrace);
}

/// Writes to the IDE / `flutter logs` console, hiding sensitive values.
class ConsoleLogger implements AppLogger {
  const new({this.minLevel = LogLevel.debug, this.name = 'app'});

  final LogLevel minLevel;
  final String name;

  @override
  void log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < minLevel.index) return;
    developer.log(
      redact(message),
      name: '$name.${level.name}',
      level: 500 + level.index * 300,
      error: error,
      stackTrace: stackTrace,
    );
  }
}

/// Discards everything. Handy in tests.
class SilentLogger implements AppLogger {
  const new();

  @override
  void log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {}
}

final _secretPattern = RegExp(
  r'(authorization|token|password|secret|api[_-]?key)(["\s:=]+)([^\s",}]+)',
  caseSensitive: false,
);

/// Masks values that look like credentials before they reach any log.
String redact(String input) =>
    input.replaceAllMapped(_secretPattern, (m) => '${m[1]}${m[2]}***');
