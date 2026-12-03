# kit_sync

Offline-first synchronisation engine. Pure Dart — storage and transport are
interfaces, so it works with Drift + HTTP (provided) or anything else.

```mermaid
flowchart LR
    W["local write"] --> DB[("DB")]
    W --> O[("Outbox")]
    O -- push --> S["Server"]
    S -- "pull (cursor)" --> A["SyncAdapter"] --> DB
```

## Pieces

| Type | Role |
|---|---|
| `ChangeRecorder` | `.none()` for offline, `OutboxChangeRecorder` for hybrid — the single switch |
| `OutboxStore` | durable queue (`DriftOutboxStore` in kit_data, `InMemoryOutboxStore` for tests) |
| `SyncCursorStore` | last pulled position per entity |
| `SyncTransport` | talks to the server (`HttpSyncTransport` in kit_network) |
| `SyncAdapter` | per entity: applies pulled changes to local tables |
| `ConflictPolicy` | `ClientWinsWhilePending` (default) · `LastWriteWins` · `ServerWins` |
| `RetryPolicy` | exponential backoff 5 s → 30 min, ±20 % jitter |
| `SyncEngine` | runs the cycle, exposes `SyncStatus` |

## Using the engine

```dart
final engine = SyncEngine(
  outbox: DriftOutboxStore(db),
  cursors: DriftCursorStore(db),
  transport: HttpSyncTransport(api),
  adapters: [NoteSyncAdapter(local: notes, outbox: outbox)],
);

engine.startAutoSync(const Duration(minutes: 15));
await engine.sync();                 // concurrent calls share one cycle
engine.watchStatus().listen(print);  // phase, pendingCount, lastSyncedAt, lastFailure
```

## Guarantees

- Push before pull.
- Cursor saved only after its page is applied.
- Entries the server neither accepts nor rejects are retried later — never in
  a tight loop.
- Permanently rejected entries are dropped and logged.

Server contract: [docs/sync-protocol.md](../../docs/sync-protocol.md).
