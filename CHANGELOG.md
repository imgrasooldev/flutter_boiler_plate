# Changelog

All notable changes to this kit. Format: [Keep a Changelog](https://keepachangelog.com);
packages follow [semver](https://semver.org).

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
