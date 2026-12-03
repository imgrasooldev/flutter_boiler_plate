/// Offline-first synchronisation.
///
/// ```text
///  write ──► local DB ─┐ (same transaction)
///                      └► outbox ──push──► server
///  server ──pull (cursor)──► SyncAdapter ──► local DB ──► UI stream
/// ```
///
/// The engine knows nothing about HTTP or SQL: it talks to `SyncTransport`,
/// `OutboxStore` and `SyncCursorStore`, which apps implement (or take from
/// `kit_network` and `kit_data`).
library;

export 'src/change_recorder.dart';
export 'src/conflict_policy.dart';
export 'src/models/outbox_entry.dart';
export 'src/models/record_meta.dart';
export 'src/models/sync_status.dart';
export 'src/models/transport_models.dart';
export 'src/retry_policy.dart';
export 'src/stores/in_memory_stores.dart';
export 'src/stores/outbox_store.dart';
export 'src/sync_adapter.dart';
export 'src/sync_engine.dart';
export 'src/sync_transport.dart';
