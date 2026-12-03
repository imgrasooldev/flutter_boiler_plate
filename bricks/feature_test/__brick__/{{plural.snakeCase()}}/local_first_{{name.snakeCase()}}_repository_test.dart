import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:template_app/app/database/app_database.dart';
import 'package:template_app/features/{{plural.snakeCase()}}/data/local/{{name.snakeCase()}}_local_source.dart';
import 'package:template_app/features/{{plural.snakeCase()}}/data/repositories/local_first_{{name.snakeCase()}}_repository.dart';
import 'package:template_app/features/{{plural.snakeCase()}}/domain/entities/{{name.snakeCase()}}_draft.dart';

void main() {
  late AppDatabase db;
  late LocalFirst{{name.pascalCase()}}Repository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = LocalFirst{{name.pascalCase()}}Repository(
      local: {{name.pascalCase()}}LocalSource(db),
      changes: const ChangeRecorder.none(),
      ids: SequentialIdGenerator(),
      clock: FixedClock(DateTime.utc(2026)),
    );
  });

  tearDown(() => db.close());

  test('saves and lists', () async {
    await repository.save(const {{name.pascalCase()}}Draft(title: 'First'));

    final items = await repository.watchAll().first;

    expect(items.single.title, 'First');
  });

  test('rejects an empty title', () async {
    final result = await repository.save(const {{name.pascalCase()}}Draft(title: ' '));

    expect(result.failureOrNull, isA<ValidationFailure>());
  });

  test('delete hides the item', () async {
    final saved = await repository.save(const {{name.pascalCase()}}Draft(title: 'Temp'));

    await repository.delete(saved.valueOrNull!.id);

    expect(await repository.watchAll().first, isEmpty);
  });
}
