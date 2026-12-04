# Developer tools

Three tools that make day-to-day work faster. None of them ships to users,
and each can be removed on its own.

| Tool | What it gives you | Remove it |
|---|---|---|
| Mock server | Online / hybrid apps run with no backend | `MOCK_SERVER: false` everywhere, delete `lib/app/mock/` and its lines in `injector.dart` |
| Developer menu | Server switch, network log, sync, flags, test tools | delete the `DebugModule()` line in `app_modules.dart` and `features/debug/` |
| Widget catalog | Every kit_ui widget in light, dark and big text | delete `apps/catalog/` and its line in the root `pubspec.yaml` |

## Mock server

`MockBackend` (kit_network) is a whole backend in memory that speaks
[the contract](backend-contract.md): sign-in, `me`, sign-out, delete account,
app config, sync push / pull, and REST for **any** resource
(`GET/POST /v1/<things>`, `GET/PUT/PATCH/DELETE /v1/<things>/<id>`) — no
code per entity. REST and sync share one store, so a note saved over REST is
pulled by sync too. Nothing leaves the device (`https://mock.invalid`).

```bash
cd apps/template_app
flutter run --dart-define-from-file=env/mock.json   # hybrid + mock server
```

Or set `"MOCK_SERVER": true` in any non-production env file. Production
builds ignore it.

- **Sign in** with any email and any password. The password `wrong` returns
  a 422 with field errors, to see the error state.
- **Data survives restarts** (kept in preferences). Clear it from the
  developer menu.
- **Slow or flaky network**: switches in the developer menu (2 s latency,
  30% of requests fail with 503).
- **Routes only your app has**: add a handler in `lib/app/mock/mock_server.dart`:

  ```dart
  handlers: [
    (request, backend) => request.path == '/v1/orders/checkout'
        ? const MockResponse.ok({'status': 'paid'})
        : null,                       // null → built-in routes answer
  ],
  ```

- **Tests**: `ApiClient.create(..., httpAdapter: MockBackend(latency: Duration.zero))`
  runs the real network stack (interceptors, refresh, error mapping) against
  it — see `test/app/app_flow_test.dart` (hybrid: sign in → note → synced).

When the real backend is ready, set `API_BASE_URL` and `MOCK_SERVER: false`.
The app does not change.

## Developer menu

Settings → **Developer menu**, in development and staging builds only
(`app_modules.dart` leaves `DebugModule` out when `APP_ENV` is `production`,
so its code is not even compiled into the store build).

| Section | Use |
|---|---|
| Build | Environment, data mode, base URL, mock on/off, version — selectable to copy into a bug report |
| Server | Point this install at another server (a laptop on the LAN: `http://192.168.1.5:8000`, Android emulator → host: `http://10.0.2.2:8000`) or turn the mock server on/off. Saved on the device, applied on the next start (`ServerOverride`) |
| Mock server | Slow network, flaky network, clear its data |
| Network log | Last 100 requests: method, path, status, time. No bodies or headers are kept (tokens, personal data) |
| Sync | Waiting changes, last sync, last error, "Sync now" (hybrid) |
| Remote config | Current flags, refresh |
| Tools | Test notification, test crash report (goes through the user's crash consent) |

Add your own tools to `features/debug/presentation/debug_page.dart`.

## Widget catalog

`apps/catalog` is a [Widgetbook](https://www.widgetbook.io) of every kit_ui
widget and token, with knobs to change text and states live, light/dark
themes, text scale up to 300% and an inspector.

```bash
cd apps/catalog
flutter run -d chrome          # or -d windows / macos
```

Add a widget to kit_ui → add one `WidgetbookComponent` in
`apps/catalog/lib/use_cases.dart`. `test/catalog_test.dart` renders every use
case, so a broken widget fails CI.

The kit uses `package:material_ui`, while `Widgetbook.material` builds with
`package:flutter/material` — so `main.dart` wires the app and theme by hand
(`Widgetbook` + `ThemeAddon<ThemeData>`). Keep it that way when updating.
