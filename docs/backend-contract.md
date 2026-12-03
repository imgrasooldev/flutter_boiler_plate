# Backend contract

Flutter Kit does not care what the server is written in. Laravel, FastAPI,
Django, Express, Go — if it speaks the small HTTP contract below, every data
mode works. Paths are defaults; change them in one place each.

| What               | Endpoint                         | Used in          | Change it in                          |
|--------------------|----------------------------------|------------------|---------------------------------------|
| Sign in            | `POST /v1/auth/login`            | online, hybrid   | `AuthEndpoints`                       |
| Current user       | `GET /v1/auth/me`                | online, hybrid   | `AuthEndpoints`                       |
| Sign out           | `POST /v1/auth/logout`           | online, hybrid   | `AuthEndpoints`                       |
| App config / flags | `GET /v1/app-config`             | online, hybrid   | `HttpRemoteConfigSource(path:)`       |
| Sync push / pull   | `POST /v1/sync/push`, `GET /v1/sync/pull` | hybrid  | `HttpSyncTransport`                   |
| Feature REST       | e.g. `GET/PUT/DELETE /v1/notes`  | online           | the feature's `*RemoteSource`         |

Every request carries `Authorization: Bearer <token>` and
`Accept: application/json`.

## Response envelopes

Both `{"data": …}` and bare bodies are accepted everywhere
(`unwrapData` / `unwrapObject` in `kit_network`).

## Sign-in

Request: `{"email", "password", "device_name"}` as JSON.

Response — any of these:

```jsonc
{"token": "…", "user": {"id": 7, "name": "Sara", "email": "sara@example.com"}}   // Laravel Sanctum
{"access_token": "…", "token_type": "bearer"}                                     // FastAPI + JWT
{"data": {"token": "…", "user": {…}}}                                              // wrapped
```

No `user` in the answer → the app calls `me` right after. Any **401** from
any endpoint signs the user out.

> FastAPI's `OAuth2PasswordRequestForm` expects a *form* with `username`;
> accept JSON `{email, password}` in your login route instead, or change
> `AuthRepository.signIn` — it is one method.

## Errors

| Status | Meaning in the app       | Body the app reads                                  |
|--------|--------------------------|-----------------------------------------------------|
| 401/403| signed out               | —                                                   |
| 404    | not found                | —                                                   |
| 409    | conflict                 | —                                                   |
| 422    | form errors              | any format below                                    |
| 400    | form errors *if* fields are present, otherwise server error |                  |
| 5xx    | server problem, retried  | `message` / `detail` / `error` (for logs)           |

Field errors are read from all common shapes:

```jsonc
{"message": "…", "errors": {"email": ["Taken."]}}                  // Laravel
{"detail": [{"loc": ["body", "email"], "msg": "Taken."}]}          // FastAPI / Pydantic
{"email": ["Taken."]}                                              // Django REST
{"errors": [{"field": "email", "message": "Taken."}]}              // plain
```

## Pagination

Cursor paging. `readPage(json, Item.fromJson)` understands:

```jsonc
{"data": [...], "next_cursor": "abc"}            // Laravel cursorPaginate
{"items": [...], "meta": {"next_cursor": "abc"}} // FastAPI / generic
{"results": [...], "next": "https://…?cursor=abc"} // Django REST
[...]                                             // single page
```

Send the cursor back as `?cursor=abc`. No cursor → last page.

## App config

See [App services → remote config](app-services.md#remote-config-feature-flags-and-forced-updates).

## Sync

See [Sync protocol](sync-protocol.md).
