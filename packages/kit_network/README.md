# kit_network

HTTP that never throws into your UI.

## ApiClient

```dart
final api = ApiClient.create(
  baseUrl: config.apiBaseUrl!,
  tokens: SecureTokenStore(),
  onUnauthorized: () => router.go('/login'),
);

final Result<List<NoteDto>> notes = await api.get(
  '/v1/notes',
  decode: (json) => [for (final e in (json! as Map)['data'] as List) NoteDto.fromJson(e)],
);
```

`get` · `post` · `put` · `delete`, each with an optional `CancelToken`.

## Error mapping

| Dio | Failure |
|---|---|
| connection error | `NetworkFailure(offline)` |
| connect/send/receive timeout | `NetworkFailure(timeout)` |
| cancelled | `NetworkFailure(cancelled)` |
| 401 / 403 | `AuthFailure` |
| 404 | `NotFoundFailure` |
| 409 | `ConflictFailure` |
| 422, or 400 with fields (Laravel, FastAPI, Django REST) | `ValidationFailure(fieldErrors: {field: first message})` |
| other 4xx / 5xx | `NetworkFailure(server, statusCode)` |

## HttpSyncTransport

Implements `SyncTransport` from kit_sync against `POST /v1/sync/push` and
`GET /v1/sync/pull`. See [docs/sync-protocol.md](../../docs/sync-protocol.md).
