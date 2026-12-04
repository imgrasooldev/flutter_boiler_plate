# Changelog

All notable changes to this kit. Format: [Keep a Changelog](https://keepachangelog.com);
packages follow [semver](https://semver.org).

## [Unreleased]

### Added

- `UserVerifier` (kit_core) with `BiometricKind`, `VerificationResult`, `confirm()`, `NoUserVerifier`, `FakeUserVerifier`; `LocalUserVerifier` (kit_app, `local_auth`), registered app-wide.
- App lock: knows face vs fingerprint (`state.kind`), saved lock-after time (`setTimeout`, `timeoutChoices`), why a check failed (`state.lastResult`: lockedOut, notSetUp). No new screens — logic only.
- Deleting the account asks for fingerprint / face first (skipped on devices without a lock).

### Changed

- `BiometricAuth` in the app-lock feature is replaced by `UserVerifier`.

## [0.5.0] — 2026-12-05

### Added

- **Mock server** — `MockBackend` (kit_network): the whole backend contract in memory (auth, app config, sync push/pull, REST for any resource), saved between runs, slow / flaky modes, custom handlers. `MOCK_SERVER` in env files, `env/mock.json`, `AppConfig.useMockServer` (never in production).
- **Developer menu** (`DebugModule`, development and staging only): build facts, server switch (`ServerOverride`, applied on next start), mock-server controls, network log (`NetworkLog`, `NetworkLogInterceptor` — no bodies), sync status and "sync now", remote-config flags, test notification and crash report.
- **Widget catalog** — `apps/catalog` (Widgetbook): every kit_ui widget and token with knobs, light/dark, text scale; a test renders every use case.
- `configureDependencies(tokens:)` for tests; full-app test of the hybrid flow against the mock server.
- Docs: developer tools.

### Fixed

- Online and hybrid apps showed "Page not found" on first launch: the onboarding and sign-in guards sent each other back and forth. A guard that answers with the current page now means "stay here".

## [0.4.0] — 2026-12-05

### Added

- Store compliance: in-app **account deletion** (`DELETE /v1/auth/me`) with local data wipe; local data also wiped when a different user signs in; iOS `PrivacyInfo.xcprivacy`; privacy policy / terms links (`PRIVACY_POLICY_URL`, `TERMS_URL`); opt-in consent for analytics and crash reports (`PrivacyConsent`, `ConsentAnalytics`, `ConsentCrashReporter`); About section with licences and version.
- Security: silent **token refresh** with single-flight retry (`refresh_token`, `/v1/auth/refresh`); obfuscated release builds with uploaded symbols; `SecureScreen` (Android `FLAG_SECURE`, iOS app-switcher cover); opt-in **database encryption** (SQLite3MultipleCiphers, key in keychain, `ENCRYPT_DATABASE`).
- Network: `ApiClient.upload` (multipart with progress, `UploadFile`), `patch`, `headers` callback (`Accept-Language` follows the app language), `RetryInterceptor` for GET/HEAD on timeouts and 502–504.
- `kit_core` — `AppReview` + `ReviewPrompter` (rating at good moments), `ensurePermission` + `PermissionAccess`, `Billing` interface (`NoBilling`, `FakeBilling`), `Notifier.hasPermission`, `wipeDatabase` (kit_data).
- `template_app` — review module (Settings → Feedback, asks after saving notes), explain-first permission dialogs (`askPermission`), Android App Links (`DEEP_LINK_HOST`), Windows / macOS / Linux folders.
- Tests: golden tests (light, dark, Urdu RTL), accessibility guideline tests, coverage gate in CI (`melos run test:coverage`, `melos run coverage`).
- Repo: LICENSE (MIT), SECURITY.md, PR and issue templates, CODEOWNERS example, Dependabot (pub + GitHub Actions).
- Docs: security, store compliance, permissions, deep links, in-app purchases.

### Fixed

- Urdu (and every non-English locale) failed to open: the app now uses the `material_ui` / `cupertino_ui` localisation delegates (`appLocalizationsDelegates`).
- CI never started: `.fvmrc` had a UTF-8 byte-order mark the Flutter setup action could not parse.

## [0.3.0] — 2026-12-04

### Added

- Backend-agnostic networking: validation errors from Laravel, FastAPI/Pydantic, Django REST and plain formats; `readMessage`, `unwrapData`/`unwrapObject`, `readPage` (cursor paging for all three); 400-with-fields → `ValidationFailure`.
- Auth works with `token` or `access_token`, fetches `me` when login returns no user; paths in `AuthEndpoints`.
- `kit_core` — `Notifier` (+ `NoopNotifier`, `FakeNotifier`), `PushMessaging`, `CrashReporter`, `PageResult`/`PageFetcher`.
- `kit_app` — `LocalNotifier`, `PagedCubit`, `FeatureModule.wrapApp`, `ActiveModules`.
- `kit_ui` — `PagedListView`.
- `template_app` — app lock (biometric/PIN), notifications settings, notification taps open routes, background sync (WorkManager / BGTaskScheduler), env-based Android app id + name, release signing via `key.properties`, generated icons and splash.
- Tests: login page, onboarding guard, update gate, app lock, full-app flow, error formats, paging; `integration_test/` for devices.
- Tooling: `melos run brand`, `melos run version:bump`, `tool/brand_splash.dart`, `tool/bump_version.dart`.
- CI: APK + web builds; `integration.yaml` (Android emulator); `release.yaml` (tag → AAB, APK, web, unsigned iOS → GitHub release).
- Docs: backend contract, notifications, background sync, operations.

## [0.2.0] — 2026-12-04

### Added

- `FeatureModule` hooks: `enabledIn(mode)`, `initialize`, `redirect` (route guards), `routerRefresh`, `settingsSections`; `resolveModules()` replaces `assertModulesSupport()`.
- `kit_core` — `ConnectivityMonitor`, `Analytics`, `RemoteConfig` + `RemoteConfigService` (stale-while-revalidate), `AppVersion`, `SessionExpiry`; `PreferencesStore` moved here.
- `kit_sync` — `SyncEngine.syncOnReconnect()`.
- `kit_network` — `HttpRemoteConfigSource`; `ApiClient.create(httpAdapter:)` for scripted tests.
- `kit_data` — `DatabaseBackup` (JSON export / transactional restore with schema checks).
- `kit_ui` — `OfflineBanner`.
- `kit_app` — `ConnectivityPlusMonitor`, `AnalyticsRouteObserver`, `RouterRefresh`.
- `template_app` — onboarding, sign-in with guard and account tile (online/hybrid), backup & restore (offline), offline banner, forced/optional update gate; English + Urdu strings.
- Docs: `docs/app-services.md`.

## [0.1.0] — 2026-12-03

### Added

- Pub workspace monorepo with Melos scripts (`check`, `analyze`, `test`, `format`, `gen`).
- `kit_core` — `Result`, sealed `Failure`, `AppConfig`, `DataMode`, `Clock`, UUID v7 ids, redacting logger, `TokenStore`.
- `kit_sync` — `SyncEngine`, outbox, cursor pull, conflict policies, retry with jitter.
- `kit_network` — typed `ApiClient`, Dio error mapping (incl. Laravel 422), auth interceptor, `HttpSyncTransport`.
- `kit_data` — Drift connection, `SyncColumns`, `DriftOutboxStore`, `DriftCursorStore`, preferences, secure token store.
- `kit_ui` — tokens, Material 3 theme, buttons, fields, state views, confirm dialog.
- `kit_app` — `FeatureModule`, `bootstrap()`, `AppBlocObserver`.
- `template_app` — notes (reference feature, all three data modes) and settings (theme, language, sync status); English + Urdu.
- Mason bricks `feature` and `feature_test`.
- CI: format, generated-code check, analyze, tests, gitleaks.
- Documentation set under `docs/`.
