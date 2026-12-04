/// Local persistence building blocks.
///
/// Apps own their Drift database (tables are feature-specific); this package
/// gives them the connection, the shared sync columns, and ready-made
/// storage for the outbox, cursors, preferences, secrets and backups.
library;

export 'package:kit_core/kit_core.dart'
    show InMemoryPreferencesStore, PreferencesStore;

export 'src/backup/database_backup.dart';
export 'src/database/open_connection.dart';
export 'src/database/sync_columns.dart';
export 'src/database/wipe_database.dart';
export 'src/storage/preferences_store.dart';
export 'src/storage/secure_token_store.dart';
export 'src/sync/drift_sync_stores.dart';
