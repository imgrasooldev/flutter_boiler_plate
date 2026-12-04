import 'package:drift/drift.dart';

/// Deletes every row of every table — features' tables and the kit's own
/// (outbox, sync cursors) — in one transaction. The schema stays.
///
/// Used when the account is deleted, or when a *different* person signs in
/// on this device, so nobody sees someone else's data.
Future<void> wipeDatabase(GeneratedDatabase db) async {
  final tables = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'android_%'",
      )
      .get();
  await db.transaction(() async {
    for (final row in tables) {
      await db.customStatement('DELETE FROM "${row.read<String>('name')}"');
    }
  });
  db.notifyUpdates({
    for (final table in db.allTables) TableUpdate.onTable(table),
  });
}
