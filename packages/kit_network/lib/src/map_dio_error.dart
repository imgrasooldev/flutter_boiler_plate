import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';

/// Translates a Dio error into the app's typed [Failure].
///
/// The UI can then say "you are offline" vs "server is busy" vs "check
/// this field" instead of one generic "something went wrong".
Failure mapDioError(Object error, StackTrace stackTrace) {
  if (error is! DioException) {
    return UnexpectedFailure(cause: error, stackTrace: stackTrace);
  }
  final status = error.response?.statusCode;

  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => NetworkFailure(
      NetworkFailureKind.timeout,
      cause: error,
      stackTrace: stackTrace,
    ),
    DioExceptionType.connectionError => NetworkFailure(
      NetworkFailureKind.offline,
      cause: error,
      stackTrace: stackTrace,
    ),
    DioExceptionType.cancel => NetworkFailure(
      NetworkFailureKind.cancelled,
      cause: error,
    ),
    DioExceptionType.badResponse => switch (status) {
      401 || 403 => AuthFailure(cause: error),
      404 => NotFoundFailure(cause: error),
      409 => ConflictFailure(cause: error),
      422 => ValidationFailure(
        fieldErrors: _laravelFieldErrors(error.response?.data),
        message: _message(error.response?.data),
        cause: error,
      ),
      _ => NetworkFailure(
        NetworkFailureKind.server,
        statusCode: status,
        cause: error,
        stackTrace: stackTrace,
      ),
    },
    _ => UnexpectedFailure(cause: error, stackTrace: stackTrace),
  };
}

/// Reads Laravel's `{"errors": {"field": ["message"]}}` validation format.
Map<String, String> _laravelFieldErrors(Object? body) {
  if (body is! Map || body['errors'] is! Map) return const {};
  final errors = body['errors'] as Map;
  return {
    for (final MapEntry(:key, :value) in errors.entries)
      '$key': value is List && value.isNotEmpty ? '${value.first}' : '$value',
  };
}

String? _message(Object? body) =>
    body is Map && body['message'] is String ? body['message'] as String : null;
