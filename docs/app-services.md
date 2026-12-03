# App services: one list, three modes

Every app needs the same handful of things around its features: a welcome
screen, sign-in, an "you're offline" strip, a way to force an update, screen
analytics, and — for apps without a server — backup. In Flutter Kit each of
these is either a **feature module** that switches itself on for the right
data mode, or a **service** the composition root wires per mode.

```dart
// apps/template_app/lib/app/app_modules.dart
const List<FeatureModule> appModules = [
  OnboardingModule(), // every mode
  AuthModule(),       // online + hybrid
  NotesModule(),      // every mode
  SettingsModule(),   // every mode
  BackupModule(),     // offline only
];
```

You keep every module listed. `resolveModules(appModules, config.dataMode)`
keeps only the ones whose `enabledIn(mode)` says yes, so one codebase builds
an offline app, an online app or a hybrid app with no `if`s scattered around.

## Who is on in which mode

| Service / module      | offline                  | online                      | hybrid                                |
|-----------------------|--------------------------|-----------------------------|---------------------------------------|
| Onboarding            | ✓                        | ✓                           | ✓                                     |
| Sign-in + route guard | —                        | ✓                           | ✓ (cached session works offline)      |
| Offline banner        | —                        | ✓ "needs a connection"      | ✓ "saved, will sync later"            |
| Sync on reconnect     | —                        | —                           | ✓                                     |
| Remote config / flags | defaults only            | `GET /v1/app-config`        | `GET /v1/app-config`                  |
| Force / soft update   | never shows              | ✓                           | ✓                                     |
| Screen analytics      | ✓                        | ✓                           | ✓                                     |
| Backup & restore file | ✓                        | — (server has the data)     | — (would fight with sync)             |

## Module hooks

`FeatureModule` has a few optional hooks beyond routes and DI. A module only
overrides what it needs:

| Hook                       | Used for                                                   |
|----------------------------|------------------------------------------------------------|
| `enabledIn(mode)`          | Switch the whole module on/off per data mode               |
| `initialize(di)`           | Fast local start-up work (restore session, read a flag)    |
| `redirect(di)`             | Route guard. Guards run in module order; first answer wins |
| `routerRefresh(di)`        | Stream that makes the router re-check its guards           |
| `settingsSections(di)`     | Tiles on the Settings screen, without Settings importing you |

`/` always means "the first tab", so a guard can send people home without
knowing which feature that is.

## Sign-in (`AuthModule`)

Token auth in the Laravel Sanctum shape:

| Call                   | Body                                 | Answer                        |
|------------------------|--------------------------------------|-------------------------------|
| `POST /v1/auth/login`  | `{email, password, device_name}`     | `{token, user}` (or in `data`) |
| `GET /v1/auth/me`      | —                                    | `{user}`                      |
| `POST /v1/auth/logout` | —                                    | `204`                         |

* The token goes to the keychain (`SecureTokenStore`), the user to
  preferences. On the next start the session is restored **without the
  network**, so a hybrid app opens straight into its data on a plane.
* A **401 from any request** calls `SessionExpiry.notify()`; `AuthRepository`
  listens and signs out; the router guard sends the user to `/login` and
  back to where they were (`?from=`) after signing in.
* Sign-out is local first (instant, works offline), then tells the server on
  a best-effort basis.

## Connectivity

`ConnectivityMonitor` (kit_core) is a *hint*: Wi-Fi with a captive portal
still says "online". It is used for two things only — the banner, and
`SyncEngine.syncOnReconnect(...)`, which syncs the moment the connection
comes back. Requests are never blocked because of it; the request itself is
the real test.

Offline apps get `AlwaysOnline`, tests get `FakeConnectivityMonitor`.

## Remote config, feature flags and forced updates

`RemoteConfigService` is stale-while-revalidate:

1. `load()` reads the last cached copy before the first frame (works offline).
2. `refresh()` fetches in the background; a failure keeps the old copy.

The endpoint returns:

```json
{
  "min_version": "1.4.0",
  "latest_version": "1.6.2",
  "store_url": "https://example.com/app",
  "flags": { "new_editor": true, "max_attachments": 5 }
}
```

* below `min_version` → a full-screen "Update required" that cannot be dismissed;
* below `latest_version` → a slim "new version" strip with *Later*;
* flags: `di<RemoteConfigService>().current.flag('new_editor')`.

Offline apps use `StaticRemoteConfigSource` — defaults, no network.

## Analytics

Screens call nothing. `AnalyticsRouteObserver` logs every route with a
`name:`, and `Analytics` is an interface: `LoggingAnalytics` in development,
`NoopAnalytics` in production until you register a Firebase / PostHog
adapter in `injector.dart`. Crashes already go through `bootstrap`'s
`reportError`.

## Backup & restore (`BackupModule`)

For offline apps the phone is the only copy of the data, so Settings gets
**Back up to a file** (system share sheet → Drive, e-mail, Files…) and
**Restore from a file** (file picker).

`DatabaseBackup` (kit_data) writes every table to JSON with the schema
version, and restores in **one transaction** — a broken file changes
nothing. Backups from a newer app version are refused. Internal `kit_*`
tables (outbox, cursors) are never exported.
