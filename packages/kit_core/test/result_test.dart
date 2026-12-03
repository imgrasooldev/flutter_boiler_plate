import 'package:kit_core/kit_core.dart';
import 'package:test/test.dart';

void main() {
  group('Result', () {
    test('map transforms Ok and keeps Err untouched', () {
      const failure = NotFoundFailure();

      expect(const Result.ok(2).map((v) => v * 10), const Result.ok(20));
      expect(
        const Result<int>.err(failure).map((v) => v * 10),
        const Result<int>.err(failure),
      );
    });

    test('andThen short-circuits on the first failure', () async {
      var secondStepRan = false;

      final result = await const Result<int>.err(StorageFailure()).andThen((v) {
        secondStepRan = true;
        return Result.ok(v + 1);
      });

      expect(result.isErr, isTrue);
      expect(secondStepRan, isFalse);
    });

    test('guard turns a thrown error into UnexpectedFailure', () async {
      final result = await guard<int>(() => throw StateError('boom'));

      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });

    test('guard uses the custom error mapper when given', () async {
      final result = await guard<int>(
        () => throw const FormatException(),
        onError: (e, s) => StorageFailure(cause: e),
      );

      expect(result.failureOrNull, isA<StorageFailure>());
    });
  });

  group('DataMode.parse', () {
    test('reads known values and falls back to offline', () {
      expect(DataMode.parse('Hybrid'), DataMode.hybrid);
      expect(DataMode.parse('online'), DataMode.online);
      expect(DataMode.parse(''), DataMode.offline);
      expect(DataMode.parse(null), DataMode.offline);
    });
  });

  group('redact', () {
    test('masks tokens and passwords', () {
      expect(
        redact('Authorization: Bearer abc password=hunter2'),
        isNot(contains('hunter2')),
      );
    });
  });
}
