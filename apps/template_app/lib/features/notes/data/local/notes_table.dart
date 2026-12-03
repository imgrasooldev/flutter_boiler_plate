import 'package:drift/drift.dart';
import 'package:kit_data/kit_data.dart';

/// The `notes` SQLite table. `SyncColumns` adds id, timestamps, soft delete
/// and version, so this table can sync without any schema change.
@DataClassName('NoteRow')
@TableIndex(name: 'notes_updated_at', columns: {#updatedAt})
class Notes extends Table with SyncColumns {
  TextColumn get title => text().withLength(max: 120)();
  TextColumn get body => text().withDefault(const Constant(''))();
}
