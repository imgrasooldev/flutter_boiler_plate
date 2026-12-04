# Backend contract

Flutter Kit does not care what the server is written in. Laravel, FastAPI,
Django, Express, Go — if it speaks the small HTTP contract below, every data
mode works. Paths are defaults; change them in one place each.

Until the server exists, the in-memory `MockBackend` answers this whole
contract (`env/mock.json`) — see [Developer tools](developer-tools.md). It is
also a working reference of the expected answers.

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

No `user` in the answer → the app calls `me` right after.

### Refresh tokens (optional, JWT backends)

If the login answer also has `"refresh_token"`, an expired access token is
renewed silently: on a **401** the app sends `POST /v1/auth/refresh`
`{"refresh_token": "…"}` once (even if ten requests failed together) and
retries the failed requests. Answer with `token` or `access_token`, and
optionally a new `refresh_token` (rotation). Sanctum sends no refresh token,
so nothing changes there. If the refresh also fails — or there is no refresh
token — the user is signed out.

### Delete account (required by both stores)

`DELETE /v1/auth/me` → `204`. Delete or anonymise the user's data on the
server; the app then wipes its local database and signs out.

## Requests

- `Accept-Language` on every request is the app's current language (`en`,
  `ur`…) — use it for validation messages and translated content.
- File uploads are `multipart/form-data` with the file under the field name
  the feature chooses (e.g. `file`, `avatar`) plus ordinary form fields:
  Laravel `$request->file('file')`, FastAPI `file: UploadFile`, Django
  `request.FILES['file']`.
- Safe reads (GET) are retried by the app after timeouts and 502/503/504.
  Writes are never repeated by the HTTP layer.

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

## In-app purchases (only apps that sell something)

`POST /v1/billing/verify` `{"product_id", "verification_data", "source"}`.
The server checks the token with Google Play Developer API / App Store
Server API, records the entitlement, and answers `200` with what the user
now has. Never trust the app alone. See [billing.md](billing.md).

## App config

See [App services → remote config](app-services.md#remote-config-feature-flags-and-forced-updates).

## Sync

See [Sync protocol](sync-protocol.md).
