# Database (Drift)

- One SQLite file per app: `lib/app/database/app_database.dart`.
- Every table uses `SyncColumns` (id, created_at, updated_at, deleted_at,
  version) — even in offline apps, so going hybrid later needs no migration.
- Dates are stored as ISO-8601 text (`build.yaml`), so UTC stays UTC.
- Sync bookkeeping (`kit_outbox`, `kit_sync_cursors`) is created in
  `beforeOpen` and is not part of the generated schema.

## Web

Drift on the web runs SQLite as WebAssembly. Before the first web build, put
`sqlite3.wasm` (from the sqlite3 package's GitHub releases) and
`drift_worker.js` (from drift's releases, same version as `drift` in
`pubspec.lock`) into `apps/template_app/web/`. Mobile and desktop need nothing.

## Adding a table

1. Create `features/<feature>/data/local/<name>_table.dart`:
   ```dart
   @DataClassName('ExpenseRow')
   class Expenses extends Table with SyncColumns {
     IntColumn get amountMinor => integer()();   // money as integer minor units
   }
   ```
2. Add it to `@DriftDatabase(tables: [...])`.
3. Bump `schemaVersion`, add an `onUpgrade` step (`migrator.createTable(expenses)`).
4. `dart run build_runner build`
5. `dart run drift_dev make-migrations` — snapshots the schema into
   `drift_schemas/` and generates step-by-step migration helpers and tests.
6. Run `flutter test` — the generated migration test upgrades from every
   previous version.

## Rules

- Only a feature's `*_local_source.dart` writes SQL for its tables.
- Writes that must succeed together go in `localSource.transaction(...)`.
- Index columns you filter or sort by (`@TableIndex`).
- Money is an integer in minor units; never `double`.
- Never edit a released migration step — add a new one.
