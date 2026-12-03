import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:test/test.dart';

Failure respond(int status, Object? body) {
  final request = RequestOptions(path: '/x');
  return mapDioError(
    DioException.badResponse(
      statusCode: status,
      requestOptions: request,
      response: Response(
        requestOptions: request,
        statusCode: status,
        data: body,
      ),
    ),
    StackTrace.empty,
  );
}

void main() {
  group('validation errors from any backend', () {
    test('Laravel', () {
      final failure = respond(422, {
        'message': 'The email field is required.',
        'errors': {
          'email': ['The email field is required.'],
        },
      });
      expect(failure, isA<ValidationFailure>());
      expect((failure as ValidationFailure).fieldErrors, {
        'email': 'The email field is required.',
      });
    });

    test('FastAPI / Pydantic', () {
      final failure = respond(422, {
        'detail': [
          {
            'loc': ['body', 'email'],
            'msg': 'field required',
            'type': 'missing',
          },
        ],
      });
      expect((failure as ValidationFailure).fieldErrors, {
        'email': 'field required',
      });
    });

    test('Django REST (400 with a field map)', () {
      final failure = respond(400, {
        'email': ['Enter a valid email address.'],
      });
      expect((failure as ValidationFailure).fieldErrors, {
        'email': 'Enter a valid email address.',
      });
    });

    test('a 400 without field errors is a server failure', () {
      expect(respond(400, {'detail': 'Bad request'}), isA<NetworkFailure>());
    });
  });

  test('status codes map to typed failures', () {
    expect(respond(401, null), isA<AuthFailure>());
    expect(respond(404, null), isA<NotFoundFailure>());
    expect(respond(409, null), isA<ConflictFailure>());
    expect(
      (respond(503, {'detail': 'down'}) as NetworkFailure).statusCode,
      503,
    );
  });

  test('unwrapData accepts bodies with and without an envelope', () {
    expect(unwrapData({'data': 1}), 1);
    expect(unwrapData({'id': 1}), {'id': 1});
  });
}
