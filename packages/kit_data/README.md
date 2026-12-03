# kit_data

Local persistence building blocks. The app owns its Drift database; this
package supplies everything around it.

## Connection

```dart
AppDatabase(openAppDatabase('app'));   // Android, iOS, desktop, web (WASM)
```

## Sync-ready tables

```dart
@DataClassName('NoteRow')
class Notes extends Table with SyncColumns {   // id, createdAt, updatedAt, deletedAt, version
  TextColumn get title => text()();
}
```

Use `SyncColumns` even in offline apps — going hybrid later needs no migration.

## Outbox & cursors

```dart
// in MigrationStrategy.beforeOpen:
await createSyncTables(this);

final outbox  = DriftOutboxStore(db);   // joins the caller's transaction
final cursors = DriftCursorStore(db);
```

## Key-value & secrets

| Need | Use |
|---|---|
| Theme, flags, last tab | `SharedPreferencesStore` (`PreferencesStore`) |
| Session / API token | `SecureTokenStore` (Keychain / Keystore) |
| Tests | `InMemoryPreferencesStore`, `InMemoryTokenStore` |
