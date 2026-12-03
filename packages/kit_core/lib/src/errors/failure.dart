import 'package:meta/meta.dart';

/// A typed, expected failure. Infrastructure exceptions are translated into
/// one of these at the data layer, so the UI only ever sees this small set.
///
/// The hierarchy is `sealed`, so a `switch` over a [Failure] is checked for
/// exhaustiveness by the compiler.
@immutable
sealed class Failure {
  const new({this.message, this.cause, this.stackTrace});

  /// A developer-facing description. Never shown to users as-is.
  final String? message;

  /// The original error, kept for logging and crash reports.
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType(${message ?? cause ?? ''})';
}

/// Why a network call did not succeed.
enum NetworkFailureKind {
  /// The device has no usable connection.
  offline,

  /// The server did not answer in time.
  timeout,

  /// The server answered with a 5xx or an unreadable body.
  server,

  /// The request was cancelled (screen closed, newer request started).
  cancelled,
}

/// The server could not be reached, or answered with an error.
final class NetworkFailure extends Failure {
  const new(
    this.kind, {
    this.statusCode,
    super.message,
    super.cause,
    super.stackTrace,
  });

  final NetworkFailureKind kind;
  final int? statusCode;

  /// Worth retrying later without user action.
  bool get isTransient => kind != NetworkFailureKind.cancelled;
}

/// The user is not signed in, or the session expired (401/403).
final class AuthFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}

/// Input was rejected. [fieldErrors] maps a field name to its message.
final class ValidationFailure extends Failure {
  const new({
    this.fieldErrors = const {},
    super.message,
    super.cause,
    super.stackTrace,
  });

  final Map<String, String> fieldErrors;
}

/// The requested record does not exist (locally or on the server).
final class NotFoundFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}

/// The record was changed elsewhere and this write would overwrite it.
final class ConflictFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}

/// Local storage failed: disk full, corrupt file, failed migration.
final class StorageFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}

/// Anything we did not anticipate. Always logged and reported.
final class UnexpectedFailure extends Failure {
  const new({super.message, super.cause, super.stackTrace});
}
