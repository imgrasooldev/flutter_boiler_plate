import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kit_core/kit_core.dart';

/// What a restore did.
class BackupSummary {
  const new({
    required this.tables,
    required this.rows,
    required this.createdAt,
  });

  final int tables;
  final int rows;
  final DateTime createdAt;
}

/// Exports every table of a Drift database to one JSON document and restores
/// it — the offline app's answer to "I got a new phone".
///
/// Format:
///
/// ```json
/// {
///   "format": "flutter-kit-backup",
///   "format_version": 1,
///   "schema_version": 3,
///   "created_at": "2026-12-04T09:00:00Z",
///   "tables": { "notes": [ { "id": "…", "title": "…" } ] }
/// }
/// ```
///
/// Rules:
/// * A backup from a **newer** schema is refused (the app cannot understand it).
/// * A backup from an older schema is accepted only if [allowOlderSchema] —
///   columns added since then get their defaults.
/// * Restore replaces all data in one transaction: it either fully succeeds
///   or leaves the database exactly as it was.
/// * Sync bookkeeping tables (`kit_*`) are never exported.
class DatabaseBackup {
  new(this._db, {this.allowOlderSchema = true});

  static const format = 'flutter-kit-backup';
  static const formatVersion = 1;

  final GeneratedDatabase _db;
  final bool allowOlderSchema;

  Iterable<String> get _tableNames => _db.allTables
      .map((t) => t.actualTableName)
      .where((n) => !n.startsWith('kit_'));

  Future<Map<String, Object?>> export({required DateTime now}) async {
    final tables = <String, Object?>{};
    for (final table in _tableNames) {
      final rows = await _db.customSelect('SELECT * FROM "$table"').get();
      tables[table] = [for (final row in rows) _encodeRow(row.data)];
    }
    return {
      'format': format,
      'format_version': formatVersion,
      'schema_version': _db.schemaVersion,
      'created_at': now.toUtc().toIso8601String(),
      'tables': tables,
    };
  }

  /// Same as [export], as a UTF-8 JSON string ready to write to a file.
  Future<String> exportJson({required DateTime now}) async =>
      const JsonEncoder.withIndent('  ').convert(await export(now: now));

  Future<Result<BackupSummary>> restoreJson(String source) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      return Result.err(
        ValidationFailure(message: 'not a backup file', cause: error),
      );
    }
    if (decoded is! Map) {
      return const Result.err(ValidationFailure(message: 'not a backup file'));
    }
    return await restore(decoded.cast<String, Object?>());
  }

  Future<Result<BackupSummary>> restore(Map<String, Object?> backup) async {
    if (backup['format'] != format || backup['tables'] is! Map) {
      return const Result.err(ValidationFailure(message: 'not a backup file'));
    }
    final schema = (backup['schema_version'] as num?)?.toInt() ?? 0;
    if (schema > _db.schemaVersion) {
      return const Result.err(
        ValidationFailure(message: 'backup is from a newer app version'),
      );
    }
    if (schema < _db.schemaVersion && !allowOlderSchema) {
      return const Result.err(
        ValidationFailure(message: 'backup is from an older app version'),
      );
    }

    final tables = (backup['tables']! as Map).cast<String, Object?>();
    final known = _tableNames.toSet();

    return await guard(
      () async {
        var rowCount = 0;
        await _db.transaction(() async {
          for (final table in known) {
            await _db.customStatement('DELETE FROM "$table"');
          }
          for (final MapEntry(key: table, value: rows) in tables.entries) {
            if (!known.contains(table) || rows is! List) continue;
            for (final row in rows) {
              await _insert(table, (row as Map).cast<String, Object?>());
              rowCount++;
            }
          }
        });
        _db.notifyUpdates({for (final table in known) TableUpdate(table)});
        return BackupSummary(
          tables: tables.keys.where(known.contains).length,
          rows: rowCount,
          createdAt:
              DateTime.tryParse('${backup['created_at']}')?.toUtc() ??
              DateTime.utc(1970),
        );
      },
      onError: (error, stackTrace) =>
          StorageFailure(cause: error, stackTrace: stackTrace),
    );
  }

  Future<void> _insert(String table, Map<String, Object?> row) {
    final columns = row.keys.map((c) => '"$c"').join(', ');
    final marks = List.filled(row.length, '?').join(', ');
    return _db.customStatement(
      'INSERT INTO "$table" ($columns) VALUES ($marks)',
      row.values.map(_decodeValue).toList(),
    );
  }

  /// JSON has no bytes type: blobs are stored as `{"$base64": "…"}`.
  static Map<String, Object?> _encodeRow(Map<String, Object?> row) => {
    for (final MapEntry(:key, :value) in row.entries)
      key: value is Uint8List ? {r'$base64': base64Encode(value)} : value,
  };

  static Object? _decodeValue(Object? value) =>
      value is Map && value[r'$base64'] is String
      ? base64Decode(value[r'$base64']! as String)
      : value;
}
