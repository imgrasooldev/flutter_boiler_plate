# Changelog

All notable changes to this kit. Format: [Keep a Changelog](https://keepachangelog.com);
packages follow [semver](https://semver.org).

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
