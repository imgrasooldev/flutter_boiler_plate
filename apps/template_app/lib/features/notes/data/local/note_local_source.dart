import 'package:drift/drift.dart';
import 'package:kit_sync/kit_sync.dart';

import '../../../../app/database/app_database.dart';
import '../../domain/entities/note.dart';

/// All SQL for notes, in one place. Repositories call this; nothing else
/// touches the `notes` table.
class NoteLocalSource {
  new(this._db);

  final AppDatabase _db;

  $NotesTable get _notes => _db.notes;

  /// Live notes (not deleted), newest first, optionally filtered.
  Stream<List<Note>> watchAll({String query = ''}) {
    final search = query.trim();
    final select = _db.select(_notes)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    if (search.isNotEmpty) {
      select.where((t) => t.title.contains(search) | t.body.contains(search));
    }
    return select.watch().map((rows) => rows.map(_toEntity).toList());
  }

  Future<Note?> findById(String id) async {
    final row = await (_db.select(
      _notes,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  /// Sync metadata, including deleted rows. `null` if never stored here.
  Future<RecordMeta?> metaOf(String id) async {
    final row = await (_db.select(
      _notes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null
        ? null
        : RecordMeta(
            updatedAt: row.updatedAt,
            version: row.version,
            deletedAt: row.deletedAt,
          );
  }

  /// Inserts or updates. [version] and [deletedAt] are only written when
  /// given — local edits leave the server's version untouched.
  Future<void> upsert(Note note, {int? version, DateTime? deletedAt}) => _db
      .into(_notes)
      .insertOnConflictUpdate(
        NotesCompanion(
          id: Value(note.id),
          title: Value(note.title),
          body: Value(note.body),
          createdAt: Value(note.createdAt),
          updatedAt: Value(note.updatedAt),
          version: Value.absentIfNull(version),
          deletedAt: Value(deletedAt),
        ),
      );

  /// Soft delete: the row stays as a tombstone so the delete can sync.
  Future<void> markDeleted(String id, DateTime at) =>
      (_db.update(_notes)..where((t) => t.id.equals(id))).write(
        NotesCompanion(deletedAt: Value(at), updatedAt: Value(at)),
      );

  /// Runs [action] atomically: all writes inside succeed or none do.
  Future<T> transaction<T>(Future<T> Function() action) =>
      _db.transaction(action);

  Note _toEntity(NoteRow row) => Note(
    id: row.id,
    title: row.title,
    body: row.body,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
