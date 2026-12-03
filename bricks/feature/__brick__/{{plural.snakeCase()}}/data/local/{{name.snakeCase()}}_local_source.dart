import 'package:drift/drift.dart';

import '../../../../app/database/app_database.dart';
import '../../domain/entities/{{name.snakeCase()}}.dart';

class {{name.pascalCase()}}LocalSource {
  new(this._db);

  final AppDatabase _db;

  ${{plural.pascalCase()}}Table get _table => _db.{{plural.camelCase()}};

  Stream<List<{{name.pascalCase()}}>> watchAll() =>
      (_db.select(_table)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch()
          .map((rows) => rows.map(_toEntity).toList());

  Future<{{name.pascalCase()}}?> findById(String id) async {
    final row = await (_db.select(_table)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  Future<void> upsert({{name.pascalCase()}} item) =>
      _db.into(_table).insertOnConflictUpdate(
        {{plural.pascalCase()}}Companion(
          id: Value(item.id),
          title: Value(item.title),
          createdAt: Value(item.createdAt),
          updatedAt: Value(item.updatedAt),
        ),
      );

  Future<void> markDeleted(String id, DateTime at) =>
      (_db.update(_table)..where((t) => t.id.equals(id))).write(
        {{plural.pascalCase()}}Companion(deletedAt: Value(at), updatedAt: Value(at)),
      );

  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  {{name.pascalCase()}} _toEntity({{name.pascalCase()}}Row row) => {{name.pascalCase()}}(
    id: row.id,
    title: row.title,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
