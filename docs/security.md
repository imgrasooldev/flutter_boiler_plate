# Security

What the kit does for you, and the few switches to turn on per app.

| Area | Default | Where |
|---|---|---|
| Tokens | Platform keychain / keystore | `SecureTokenStore` (kit_data) |
| Expired tokens | Silent refresh + retry, then sign-out | `AuthInterceptor` (kit_network) |
| Local data on sign-in by another person | Wiped | `AuthRepository` |
| Account deletion | Settings → Account | [store-compliance.md](store-compliance.md) |
| Database encryption | **Off** (opt-in) | below |
| Screenshots of sensitive pages | Per page, opt-in | `SecureScreen` (kit_app) |
| Release builds | Obfuscated, symbols kept as CI artifact | `release.yaml` |
| Secrets in git | Blocked by gitleaks in CI | `ci.yaml` |
| Outdated packages | Weekly Dependabot PRs | `.github/dependabot.yml` |
| Crash reports / analytics | Off until the user opts in | `PrivacyConsent` |

## Tokens

The access token (and refresh token, for JWT backends) live in the iOS
Keychain / Android Keystore. `TokenStore.clear()` runs on sign-out and on a
final 401. Never put tokens in `PreferencesStore` or logs.

## Encrypting the local database (opt-in)

For apps that keep sensitive records offline (health, finance):

1. Root `pubspec.yaml` — uncomment the `hooks: user_defines: sqlite3:
   source: sqlite3mc` block (SQLite3MultipleCiphers replaces plain SQLite).
2. `env/*.json` — `"ENCRYPT_DATABASE": true`.
3. `flutter clean`, then build.

A random 256-bit key is created on first start and kept in the keychain
(`DatabaseKey`). If the cipher is missing the app refuses to open the
database rather than writing plain text.

> **Existing installs:** turning encryption on later cannot read the old
> plain database. Ship it from the first release, or write a one-time
> export/import migration. Not supported on web.

## Confirming it is really them

`UserVerifier` (kit_core) is fingerprint / face / screen lock behind an
interface; `LocalUserVerifier` (kit_app, `local_auth`) is registered in
`injector.dart`. The app lock uses it, and any feature can ask before a
sensitive action in one line:

```dart
if (!await verifier.confirm('Delete your account?')) return;
```

`confirm` is `true` when the person passed — or when the device has no lock
at all, so those users are never blocked. The template asks before
**deleting the account** (`AccountSection`). For your own handling use
`verify(reason)`, which tells `verified`, `cancelled`, `failed`,
`lockedOut`, `notSetUp` or `unavailable`. Tests use `FakeUserVerifier`;
`configureDependencies(userVerifier: …)` swaps it in for the whole app.

Remove: drop the `registerSingleton<UserVerifier>` line and `AppLockModule`;
`AccountSection` then skips the check.

## Blocking screenshots (opt-in, per page)

```dart
GoRoute(path: '/card', builder: (_, _) => const SecureScreen(child: CardPage()));
```

Android: `FLAG_SECURE` (no screenshots, blank in the recent-apps list).
iOS: the page is covered while the app is in the app switcher (iOS cannot
block screenshots). Use it only where needed — most users like screenshots.

## Obfuscation and crash symbols

`release.yaml` builds with `--obfuscate --split-debug-info=build/symbols`
and uploads the symbols as the `debug-symbols-android` artifact (90 days).
To read an obfuscated stack trace:

```bash
flutter symbolize -i stack.txt -d debug-symbols-android/app.android-arm64.symbols
```

Crash services (Sentry, Crashlytics) can upload these symbols instead —
see their Flutter guides.

## Reporting a vulnerability

See [SECURITY.md](../SECURITY.md).
