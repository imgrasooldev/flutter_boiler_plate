import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kit_sync/kit_sync.dart';

/// Creates the sync bookkeeping tables. Call from your database's
/// `MigrationStrategy.beforeOpen` — it is idempotent.
Future<void> createSyncTables(GeneratedDatabase db) async {
  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS kit_outbox (
      id TEXT NOT NULL PRIMARY KEY,
      entity_type TEXT NOT NULL,
      entity_id TEXT NOT NULL,
      operation TEXT NOT NULL,
      payload TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      attempts INTEGER NOT NULL DEFAULT 0,
      next_attempt_at INTEGER,
      last_error TEXT
    )''');
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS kit_outbox_entity '
    'ON kit_outbox (entity_type, entity_id)',
  );
  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS kit_sync_cursors (
      entity_type TEXT NOT NULL PRIMARY KEY,
      cursor TEXT NOT NULL
    )''');
}

const _outbox = 'kit_outbox';

/// Durable [OutboxStore] in the app's own SQLite file.
///
/// Because it shares the database, `enqueue` joins the caller's transaction:
/// the record and its outbox entry are saved together or not at all.
class DriftOutboxStore implements OutboxStore {
  new(this._db);

  final GeneratedDatabase _db;

  @override
  Future<void> enqueue(OutboxEntry entry) async {
    await _db.customInsert(
      'INSERT INTO $_outbox '
      '(id, entity_type, entity_id, operation, payload, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(entry.id),
        Variable.withString(entry.entityType),
        Variable.withString(entry.entityId),
        Variable.withString(entry.operation.name),
        Variable.withString(jsonEncode(entry.payload)),
        Variable.withInt(entry.createdAt.millisecondsSinceEpoch),
      ],
    );
    _notify();
  }

  @override
  Future<List<OutboxEntry>> due({
    required DateTime now,
    int limit = 100,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM $_outbox '
          'WHERE next_attempt_at IS NULL OR next_attempt_at <= ? '
          'ORDER BY created_at LIMIT ?',
          variables: [
            Variable.withInt(now.millisecondsSinceEpoch),
            Variable.withInt(limit),
          ],
        )
        .get();
    return rows.map(_fromRow).toList();
  }

  @override
  Future<bool> hasPending(String entityType, String entityId) async {
    final row = await _db
        .customSelect(
          'SELECT 1 FROM $_outbox WHERE entity_type = ? AND entity_id = ? LIMIT 1',
          variables: [
            Variable.withString(entityType),
            Variable.withString(entityId),
          ],
        )
        .getSingleOrNull();
    return row != null;
  }

  @override
  Future<void> remove(Iterable<String> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    await _db.customStatement(
      'DELETE FROM $_outbox WHERE id IN (${List.filled(list.length, '?').join(',')})',
      list,
    );
    _notify();
  }

  @override
  Future<void> markFailed(
    String id, {
    required String error,
    required DateTime retryAt,
  }) => _db.customStatement(
    'UPDATE $_outbox SET attempts = attempts + 1, next_attempt_at = ?, '
    'last_error = ? WHERE id = ?',
    [retryAt.millisecondsSinceEpoch, error, id],
  );

  @override
  Stream<int> watchPendingCount() async* {
    yield await _count();
    yield* _db
        .tableUpdates(const TableUpdateQuery.onTableName(_outbox))
        .asyncMap((_) => _count());
  }

  Future<int> _count() async {
    final row = await _db
        .customSelect('SELECT COUNT(*) AS c FROM $_outbox')
        .getSingle();
    return row.read<int>('c');
  }

  /// Raw SQL does not notify Drift's stream queries; tell it ourselves.
  void _notify() => _db.notifyUpdates({const TableUpdate(_outbox)});

  OutboxEntry _fromRow(QueryRow row) {
    DateTime? time(String column) {
      final ms = row.readNullable<int>(column);
      return ms == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    }

    return OutboxEntry(
      id: row.read<String>('id'),
      entityType: row.read<String>('entity_type'),
      entityId: row.read<String>('entity_id'),
      operation: SyncOperation.values.byName(row.read<String>('operation')),
      payload: (jsonDecode(row.read<String>('payload')) as Map)
          .cast<String, Object?>(),
      createdAt: time('created_at')!,
      attempts: row.read<int>('attempts'),
      nextAttemptAt: time('next_attempt_at'),
      lastError: row.readNullable<String>('last_error'),
    );
  }
}

/// Durable [SyncCursorStore] in the app's SQLite file.
class DriftCursorStore implements SyncCursorStore {
  new(this._db);

  final GeneratedDatabase _db;

  @override
  Future<String?> read(String entityType) async {
    final row = await _db
        .customSelect(
          'SELECT cursor FROM kit_sync_cursors WHERE entity_type = ?',
          variables: [Variable.withString(entityType)],
        )
        .getSingleOrNull();
    return row?.read<String>('cursor');
  }

  @override
  Future<void> write(String entityType, String cursor) => _db.customStatement(
    'INSERT INTO kit_sync_cursors (entity_type, cursor) VALUES (?, ?) '
    'ON CONFLICT(entity_type) DO UPDATE SET cursor = excluded.cursor',
    [entityType, cursor],
  );
}
