# Data modes

One setting — `DATA_MODE` in `env/<name>.json` — decides how an app treats the
network. Screens, blocs and repository *interfaces* are identical in all three.

## Choosing

```mermaid
flowchart TD
    Q1{"Does the app need data<br/>from other users or devices?"}
    Q1 -- No --> OFF["offline"]
    Q1 -- Yes --> Q2{"Must it keep working<br/>with no connection?"}
    Q2 -- Yes --> HYB["hybrid"]
    Q2 -- No --> ONL["online"]
```

| | offline | online | hybrid |
|---|---|---|---|
| Server | none | required | optional at runtime |
| Writes | local DB | server first, then cache | local DB + outbox, synced later |
| Reads | local DB stream | local cache stream, refresh pulls | local DB stream |
| No connection | everything works | read-only | everything works |
| Extra services | — | `ApiClient`, `TokenStore` | + `SyncEngine`, `OutboxStore`, cursors |
| Repository | `LocalFirst…` + `ChangeRecorder.none()` | `RemoteFirst…` | `LocalFirst…` + `OutboxChangeRecorder` |

## What happens on a write

### offline

```mermaid
sequenceDiagram
    participant UI
    participant Repo as LocalFirstRepository
    participant DB as SQLite
    UI->>Repo: saveNote(draft)
    Repo->>Repo: draft.validate()
    Repo->>DB: upsert (transaction)
    DB-->>UI: stream emits new list
```

### hybrid

```mermaid
sequenceDiagram
    participant UI
    participant Repo as LocalFirstRepository
    participant DB as SQLite
    participant Out as Outbox
    participant Eng as SyncEngine
    participant API as Server
    UI->>Repo: saveNote(draft)
    Repo->>DB: upsert ┐ one
    Repo->>Out: enqueue ┘ transaction
    DB-->>UI: stream emits (instantly)
    Repo->>Eng: requestSync()
    Eng->>API: POST /v1/sync/push
    API-->>Eng: accepted ids
    Eng->>Out: remove accepted
    Eng->>API: GET /v1/sync/pull?cursor=…
    API-->>Eng: changes
    Eng->>DB: apply (ConflictPolicy)
    DB-->>UI: stream emits
```

### online

```mermaid
sequenceDiagram
    participant UI
    participant Repo as RemoteFirstRepository
    participant API as Server
    participant DB as SQLite cache
    UI->>Repo: saveNote(draft)
    Repo->>API: PUT /v1/notes/{id}
    alt accepted
        API-->>Repo: saved note + version
        Repo->>DB: upsert
        DB-->>UI: stream emits
    else rejected / offline
        API-->>Repo: Failure
        Repo-->>UI: Err(failure) → translated message
    end
```

## Switching an existing app

**offline → hybrid**

1. Build the two sync endpoints ([sync-protocol.md](sync-protocol.md)).
2. Set `DATA_MODE=hybrid` and `API_BASE_URL`.
3. For each feature, return its `SyncAdapter` from `syncAdapters()`.

No schema migration: every table already has `SyncColumns`. Existing rows are
pushed on the first sync only if you enqueue them — add a one-time
"initial upload" step if users already have data.

**hybrid → online** — set the mode; features whose module has a
`RemoteFirst…` branch switch automatically. Features without one declare
`supportedModes` and the app refuses to start in an unsupported mode (fail fast,
not at runtime).

## Guarantees in every mode

- Ids are UUID v7, created on the device.
- Timestamps are UTC; converted to local time only for display.
- Deletes are soft (tombstones) so they can sync.
- The UI never awaits the network to show data it already has.
