# Flutter Kit — memory

Har naye session / developer ke liye: kaam shuru karne se pehle ye parh lein.
Aakhri update: 2026-12-04 — v0.3.0, main = `15f3432` (sab push). Android debug APK, web build, analyze aur saare tests green.

## Ye kya hai
- Reusable Flutter boilerplate (monorepo): har nai app isi se shuru hoti hai.
- Ek hi codebase teen tarah ki app banata hai: `DATA_MODE` = `offline` (server nahi), `online` (sab server par), `hybrid` (pehle phone par, phir sync). Mode `env/*.json` se aata hai.
- Repo: GitHub `flutter_boiler_plate` (main). Push = sirf GitHub; koi deploy nahi.
- Flutter 3.50.1 / Dart 3.14 (`.fvmrc`). Owner: hamesha latest Flutter aur packages ("most advance"). `package:material_ui` (flutter/material deprecated), Dart 3.14 `new(...)` constructors.

## Dhaancha
- `packages/`: kit_core (Result, Failure, config, Notifier, RemoteConfig, paging…, Flutter-free), kit_sync (outbox + SyncEngine), kit_network (Dio ApiClient, error mapping), kit_data (Drift, prefs, secure token, backup), kit_ui (design system), kit_app (FeatureModule, bootstrap, platform adapters).
- `apps/template_app`: misaal app. Har feature ek `FeatureModule`; poori app = `lib/app/app_modules.dart` ki list.
- Module khud batata hai kis mode mein on: auth sirf online/hybrid, backup sirf offline, baqi har mode.
- Module hooks: `enabledIn`, `initialize`, `redirect` (route guard), `routerRefresh`, `settingsSections`, `wrapApp`, `syncAdapters`.
- Naya feature: `mason make feature` + `app_modules.dart` mein ek line.

## Bana hua (0.1 → 0.3)
- Notes (teeno modes ki misaal), settings (theme, Urdu/English, sync card).
- Onboarding, sign-in + route guard (401 par khud sign-out, cached session offline khulta), offline banner, internet wapas aate hi sync.
- Remote config + feature flags + force/optional update (`GET /v1/app-config`).
- Backup/restore file (offline), app lock (fingerprint/face/PIN), local notifications (tap = route khulta), push sirf interface (`PushMessaging`, FCM docs mein).
- Background sync (hybrid; WorkManager / BGTaskScheduler).
- Paging: `PagedCubit` + `PagedListView` + `readPage`. Crash: `CrashReporter` interface (Noop; Sentry misaal docs mein).
- Backend koi bhi: Laravel, FastAPI, Django ke error / paging / login formats samajhta hai. Owner ne kaha backend shayad Laravel na ho, kabhi Python — is liye kuch bhi Laravel-specific nahi rakhna. Contract: `docs/backend-contract.md`.

## Commands
- Poora check (CI jaisa): `dart run melos run check --no-select`
- Drift codegen: `dart run build_runner build` (template_app mein); l10n: `flutter gen-l10n`
- Icon + splash: `dart run melos run brand` (pictures `apps/template_app/assets/brand/`)
- Version: `dart run melos run version:bump -- patch|minor|major|build`
- Chalana: `flutter run --dart-define-from-file=env/dev.json` (dev/staging/prod alag app id + naam, saath install)

## CI / release
- `ci.yaml`: format, generated code, analyze, tests, APK + web build, gitleaks.
- `integration.yaml`: Android emulator par `integration_test/` (main push, haftawar, manual). Abhi tak GitHub par ek dafa bhi nahi chala — agle push par dekhna.
- `release.yaml`: tag `v*` → AAB + APK (signing secrets optional), web zip, unsigned iOS → GitHub release.

## Yaad rakhne wali baatein
- Android: Gradle 9.5, AGP 9.3.1, Kotlin 2.4.20, compileSdk 37 (flutter_local_notifications ki wajah se), desugaring on, `FlutterFragmentActivity` (local_auth), Kotlin JVM 17 pinned, `kotlin.incremental=false` (project D: aur pub cache C: par ho to Kotlin cache tootti thi). Pehli Android build ~15–20 min (downloads).
- `flutter_launcher_icons` / native splash workspace mein add nahi ho sakte (melos ke `cli_util` se takraav) → icons global tool se, splash `tool/brand_splash.dart` se.
- Host tests mein plugins nahi hote: `configureDependencies` ko database, preferences, connectivity, notifier, installedVersion de kar chalao (dekho `test/app/app_flow_test.dart`). Spinner ho to `pumpAndSettle` atak jata hai — `settle()` loop use karo.
- Windows par atka `flutter_tester` sqlite3.dll lock kar deta hai → process band karo.
- Commit messages: `git commit -F <file>` (PowerShell here-string masla).
- Code / docs / commits mein kisi client ka naam nahi.

## Baqi (agla kaam)
- App ko asal phone / emulator par chala kar nahi dekha; iOS build check nahi hui (Mac nahi).
- In-app purchases (`kit_billing`) nahi bana — store accounts + server receipt verification chahiye.
- workmanager_android abhi purana Kotlin Gradle Plugin use karta hai (Flutter warning) — naya version aaye to update.
