import 'package:drift/drift.dart';

/// Columns every syncable table carries. Add with `with SyncColumns`:
///
/// ```dart
/// class Notes extends Table with SyncColumns {
///   TextColumn get title => text()();
/// }
/// ```
///
/// Even offline-only apps use these: switching to hybrid later then needs no
/// schema migration.
mixin SyncColumns on Table {
  /// UUID v7 generated on the device.
  TextColumn get id => text()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Soft delete (tombstone), so deletes can be synced.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// Server version; 0 until the server accepts the record.
  IntColumn get version => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
