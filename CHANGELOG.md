# Changelog

All notable changes to this kit. Format: [Keep a Changelog](https://keepachangelog.com);
packages follow [semver](https://semver.org).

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
