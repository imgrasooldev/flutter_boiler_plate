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
    DioExceptionType.badResponse => _fromResponse(
      status,
      error.response?.data,
      error,
      stackTrace,
    ),
    _ => UnexpectedFailure(cause: error, stackTrace: stackTrace),
  };
}

Failure _fromResponse(
  int? status,
  Object? body,
  DioException error,
  StackTrace stackTrace,
) {
  final fieldErrors = readFieldErrors(body);
  return switch (status) {
    401 || 403 => AuthFailure(message: readMessage(body), cause: error),
    404 => NotFoundFailure(message: readMessage(body), cause: error),
    409 => ConflictFailure(message: readMessage(body), cause: error),
    // 422: Laravel, FastAPI. 400 with field errors: Django REST, Express.
    422 => ValidationFailure(
      fieldErrors: fieldErrors,
      message: readMessage(body),
      cause: error,
    ),
    400 when fieldErrors.isNotEmpty => ValidationFailure(
      fieldErrors: fieldErrors,
      message: readMessage(body),
      cause: error,
    ),
    _ => NetworkFailure(
      NetworkFailureKind.server,
      statusCode: status,
      message: readMessage(body),
      cause: error,
      stackTrace: stackTrace,
    ),
  };
}

/// Field → first message, from whichever validation format the backend
/// speaks. No backend is assumed:
///
/// | Backend            | Body                                                   |
/// |--------------------|--------------------------------------------------------|
/// | Laravel            | `{"message": "…", "errors": {"email": ["…"]}}`         |
/// | FastAPI / Pydantic | `{"detail": [{"loc": ["body", "email"], "msg": "…"}]}` |
/// | Django REST        | `{"email": ["…"], "non_field_errors": ["…"]}`          |
/// | Plain              | `{"errors": [{"field": "email", "message": "…"}]}`     |
Map<String, String> readFieldErrors(Object? body) {
  if (body is! Map) return const {};

  // Laravel and "plain" list style.
  switch (body['errors']) {
    case final Map<Object?, Object?> errors:
      return {
        for (final MapEntry(:key, :value) in errors.entries)
          '$key': _first(value),
      };
    case final List<Object?> errors:
      return {
        for (final e in errors.whereType<Map<Object?, Object?>>())
          if (e['field'] != null) '${e['field']}': _first(e['message']),
      };
  }

  // FastAPI / Pydantic.
  if (body['detail'] case final List<Object?> detail) {
    return {
      for (final e in detail.whereType<Map<Object?, Object?>>())
        if (e['loc'] case final List<Object?> loc when loc.isNotEmpty)
          '${loc.last}': '${e['msg']}',
    };
  }

  // Django REST: the body itself is the field map.
  if (body.isNotEmpty &&
      body.values.every((v) => v is List && v.isNotEmpty) &&
      !body.containsKey('message')) {
    return {
      for (final MapEntry(:key, :value) in body.entries) '$key': _first(value),
    };
  }
  return const {};
}

/// A human message, if the server sent one (`message`, `detail` or `error`).
String? readMessage(Object? body) {
  if (body is! Map) return body is String && body.isNotEmpty ? body : null;
  for (final key in const ['message', 'detail', 'error']) {
    if (body[key] case final String text when text.isNotEmpty) return text;
  }
  return null;
}

String _first(Object? value) =>
    value is List && value.isNotEmpty ? '${value.first}' : '$value';
