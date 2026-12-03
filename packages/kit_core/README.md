# kit_core

Pure-Dart foundation. No Flutter, no I/O — safe to import from any `domain/`
layer.

## Result

```dart
Future<Result<Note>> getNote(String id);

final result = await repo.getNote(id);
switch (result) {
  case Ok(value: final note): show(note);
  case Err(:final failure):   showError(failure);
}

result.map((note) => note.title);              // Result<String>
await result.andThen((note) => repo.archive(note));  // chain fallible steps
result.valueOrNull; result.failureOrNull; result.isOk;

final safe = await guard(() => db.read(), onError: (e, s) => StorageFailure(cause: e));
```

## Failure (sealed)

| Type | Meaning |
|---|---|
| `NetworkFailure(kind: offline / timeout / server / cancelled)` | transport problems; `isTransient` |
| `AuthFailure` | 401 / 403 |
| `ValidationFailure(fieldErrors: {...})` | rejected input, per field |
| `NotFoundFailure` | missing record |
| `ConflictFailure` | changed elsewhere (409) |
| `StorageFailure` | local DB / disk |
| `UnexpectedFailure` | everything else — always logged |

Because it is `sealed`, a `switch` over `Failure` must handle every type.

## Config

```dart
final config = AppConfig.fromEnvironment();   // reads --dart-define-from-file
config.dataMode;        // DataMode.offline | online | hybrid
config.dataMode.needsServer;
config.dataMode.usesOutbox;
config.isProduction;
```

## Seams for testing

| Interface | Real | Test |
|---|---|---|
| `Clock` | `SystemClock` (UTC) | `FixedClock(..)..advance(d)` |
| `IdGenerator` | `UuidV7Generator` | `SequentialIdGenerator(prefix: 'note')` |
| `AppLogger` | `ConsoleLogger` (redacts secrets) | `SilentLogger` |
| `TokenStore` | `SecureTokenStore` (kit_data) | `InMemoryTokenStore` |
