# Sync protocol (hybrid mode)

The contract between `HttpSyncTransport` (`kit_network`) and any backend —
Laravel, FastAPI, Django, Node, Go. It needs two routes and one table per
entity. The rest of the API (auth, config, errors, paging) is in
[Backend contract](backend-contract.md).

## Push — `POST /v1/sync/push`

```json
{
  "changes": [
    {
      "id": "0193b6c2-…",              // outbox id = idempotency key
      "entity_type": "notes",
      "entity_id": "0193b6c1-…",
      "operation": "upsert",           // or "delete"
      "payload": { "id": "…", "title": "…", "updated_at": "2026-12-03T10:00:00Z", "deleted_at": null, "version": 3 },
      "created_at": "2026-12-03T10:00:00Z"
    }
  ]
}
```

Response `200`:

```json
{ "accepted": ["0193b6c2-…"], "rejected": { "0193b6c9-…": "title too long" } }
```

Server rules:

1. **Idempotent.** Store processed change ids (e.g. `sync_changes` table). A
   repeated id returns it in `accepted` without applying it again.
2. **Authorise per record.** Users may only touch their own rows.
3. **Assign `version`.** Increment on every accepted write; use it as the pull
   cursor source.
4. **Deletes are tombstones.** Set `deleted_at`; never hard-delete synced rows
   (other devices must learn about the delete).
5. `rejected` is permanent (validation, forbidden). Transient problems → return
   `5xx` for the whole request; the client retries with backoff.

## Pull — `GET /v1/sync/pull?entity=notes&cursor=…&limit=200`

```json
{
  "changes": [
    { "entity_id": "0193b6c1-…", "payload": { "id": "…", "title": "…", "updated_at": "…", "deleted_at": null, "version": 4 } }
  ],
  "next_cursor": "4512",
  "has_more": false
}
```

Server rules:

1. Return rows changed **after** `cursor`, ordered by a monotonic server
   sequence (an auto-increment `change_seq` column updated on every write —
   not `updated_at`, which can collide).
2. Include tombstones.
3. `next_cursor` = the last row's sequence. Omit `cursor` for a full sync.

## Client guarantees

- A local write and its outbox entry are saved in **one SQLite transaction**.
- Push always happens before pull.
- A cursor is stored only after its page is applied (crash → page re-pulled).
- Conflicts are decided per entity by a `ConflictPolicy`; the default
  `ClientWinsWhilePending` never overwrites an unsynced local edit.
- Failed pushes retry with exponential backoff + jitter (5 s → 30 min).

## Backend sketches

### Laravel

```php
Route::middleware('auth:sanctum')->prefix('v1/sync')->group(function () {
    Route::post('push', [SyncController::class, 'push']);
    Route::get('pull',  [SyncController::class, 'pull']);
});
```

Each syncable model: `uuid` primary key, `version`, `change_seq` (indexed),
`deleted_at`, `updated_at`, and a `user_id` scope.

### FastAPI (Python)

```python
router = APIRouter(prefix="/v1/sync", dependencies=[Depends(current_user)])

@router.post("/push")
async def push(body: PushRequest, user: User = Depends(current_user)) -> PushResponse:
    accepted, rejected = [], {}
    async with db.transaction():
        for change in body.changes:
            if await already_processed(change.id):        # idempotency
                accepted.append(change.id); continue
            error = await apply_change(user, change)        # bumps change_seq
            (rejected.__setitem__(change.id, error) if error else accepted.append(change.id))
            await mark_processed(change.id)
    return PushResponse(accepted=accepted, rejected=rejected)

@router.get("/pull")
async def pull(entity: str, cursor: int = 0, limit: int = 200, user: User = Depends(current_user)):
    rows = await changed_after(user, entity, cursor, limit + 1)   # ORDER BY change_seq
    page = rows[:limit]
    return {
        "changes": [{"entity_id": r.id, "payload": r.as_dict()} for r in page],
        "next_cursor": str(page[-1].change_seq) if page else str(cursor),
        "has_more": len(rows) > limit,
    }
```

Same columns as above: UUID primary key, `version`, indexed `change_seq`,
`deleted_at`, `updated_at`, and the owner scope.
