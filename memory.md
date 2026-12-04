# Flutter Kit — memory

Har naye session / developer ke liye: kaam shuru karne se pehle ye parh lein.
Aakhri update: 2026-12-05 — v0.5.0 + fingerprint/face logic (UserVerifier). Pehle 0.4: store, security, network, tests… Commit hash ke liye `git log -1` dekhein.

## Ye kya hai
- Reusable Flutter boilerplate (monorepo): har nai app isi se shuru hoti hai.
- Ek hi codebase teen tarah ki app banata hai: `DATA_MODE` = `offline` (server nahi), `online` (sab server par), `hybrid` (pehle phone par, phir sync). Mode `env/*.json` se aata hai.
- Repo: GitHub `flutter_boiler_plate` (main). Push = sirf GitHub; koi deploy nahi.
- Flutter 3.50.1 / Dart 3.14 (`.fvmrc`). Owner: hamesha latest Flutter aur packages ("most advance"). `package:material_ui` (flutter/material deprecated), Dart 3.14 `new(...)` constructors.

## Dhaancha
- `packages/`: kit_core (Result, Failure, config, Notifier, RemoteConfig, paging…, Flutter-free), kit_sync (outbox + SyncEngine), kit_network (Dio ApiClient, error mapping), kit_data (Drift, prefs, secure token, backup), kit_ui (design system), kit_app (FeatureModule, bootstrap, platform adapters).
- `apps/template_app`: misaal app. Har feature ek `FeatureModule`; poori app = `lib/app/app_modules.dart` ki list.
- `apps/catalog`: Widgetbook (kit_ui ke saare widgets), `flutter run -d chrome`.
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

## 0.4 mein aaya
- Store: account delete (Settings → Account, `DELETE /v1/auth/me`) + local DB wipe; doosra user sign-in kare to bhi wipe. iOS `PrivacyInfo.xcprivacy`. Privacy/terms links (`env`), Settings → Privacy (analytics/crash sirf opt-in), About (licences, version).
- Security: token refresh (`refresh_token` ho to; Sanctum par kuch nahi badalta), obfuscated release + symbols artifact, `SecureScreen` (per page), DB encryption opt-in (root pubspec hook + `ENCRYPT_DATABASE`). Docs: `docs/security.md`.
- Network: `upload()` multipart + progress, `patch()`, `headers` callback (Accept-Language = app ki zaban), GET/HEAD retry (502–504, timeout).
- Review module (rating 3 din + 5 achhe lamhe baad, 120 din mein ek dafa), `askPermission` (pehle wajah, phir system dialog, phir Settings), Android App Links (`DEEP_LINK_HOST`), `Billing` interface (default `NoBilling`, server verify lazmi — `docs/billing.md`).
- Tests: goldens (light/dark/Urdu RTL, `--tags golden --update-goldens`), a11y guideline test (har naya page `test/a11y` mein daalo), coverage gate 50% (abhi ~56%, barhate rehna).
- Repo: LICENSE MIT, SECURITY.md, PR/issue templates, CODEOWNERS (misaal, commented), Dependabot.
- Desktop folders (windows/macos/linux) — sirf mobile app ho to delete.

## 0.5 mein aaya
- Mock server: `MockBackend` (kit_network) poora contract memory mein (auth, app-config, sync, kisi bhi resource ka REST). `env/mock.json` = hybrid + mock, backend ke baghair chalti hai. Login: koi bhi email; password `wrong` = 422.
- Developer menu (`DebugModule`, sirf dev/staging; production build mein code hi nahi): server badalna (`ServerOverride`, agli dafa khulne par), mock slow/flaky, network log (body nahi), sync, flags, test notification/crash.
- Widget catalog `apps/catalog` (Widgetbook). Widgetbook `flutter/material` use karta hai — is liye `Widgetbook` + `ThemeAddon<ThemeData>` haath se (material_ui types alag hain).
- Bug theek: online/hybrid pehli dafa "Page not found" (onboarding aur sign-in guard ek doosre ko bhejte the). Ab guard current page lautaye = "yahin raho".
- Docs: `docs/developer-tools.md`.

## 0.5 ke baad (Unreleased)
- `UserVerifier` (kit_core) = fingerprint/face/screen lock interface; `LocalUserVerifier` (kit_app, local_auth) injector mein har mode mein. `verifier.confirm(reason)` = ek line ki tasdeeq (device par lock hi na ho to true).
- App lock (`AppLockCubit`): `state.kind` (face/fingerprint/screenLock/none), `setTimeout` + `timeoutChoices` (foran/30s/1m/5m, save hota hai), `state.lastResult` (lockedOut, notSetUp). Sirf logic — screens nahi badlin.
- Account delete se pehle fingerprint/face (AccountSection, verifier optional).
- Purana `BiometricAuth` hata diya; template_app ki direct `local_auth` dependency bhi (ab kit_app se aati hai).
- **Poora `melos check` is kaam par nahi chala** (owner ne kaha ghar ja kar chalayenge). Sirf kit_core `user_verifier_test` aur kit_app `local_user_verifier_test` paas hue; `app_lock_cubit_test`, analyze aur baqi tests pehle chalayein.
- Owner ka qaida: **boilerplate mein naya UI nahi banana** — sirf reusable logic/interface; screens har app apni banaye.

## Commands
- Poora check (CI jaisa): `dart run melos run check --no-select`
- Coverage: `dart run melos run test:coverage --no-select` phir `dart run melos run coverage --no-select`
- Drift codegen: `dart run build_runner build` (template_app mein); l10n: `flutter gen-l10n`
- Icon + splash: `dart run melos run brand` (pictures `apps/template_app/assets/brand/`)
- Version: `dart run melos run version:bump -- patch|minor|major|build`
- Chalana: `flutter run --dart-define-from-file=env/dev.json` (dev/staging/prod alag app id + naam, saath install); backend ke baghair online/hybrid: `env/mock.json`

## CI / release
- `ci.yaml`: format, generated code, analyze, tests, APK + web build, gitleaks.
- `integration.yaml`: Android emulator par `integration_test/` (main push, haftawar, manual).
- 0.3 tak GitHub CI har dafa Flutter setup par fail hota raha: `.fvmrc` mein UTF-8 BOM tha. 0.4 mein theek; push ke baad pehla green run confirm karna.
- `release.yaml`: tag `v*` → AAB + APK (signing secrets optional), web zip, unsigned iOS → GitHub release.

## Yaad rakhne wali baatein
- Android: Gradle 9.5, AGP 9.3.1, Kotlin 2.4.20, compileSdk 37 (flutter_local_notifications ki wajah se), desugaring on, `FlutterFragmentActivity` (local_auth), Kotlin JVM 17 pinned, `kotlin.incremental=false` (project D: aur pub cache C: par ho to Kotlin cache tootti thi). Pehli Android build ~15–20 min (downloads).
- `flutter_launcher_icons` / native splash workspace mein add nahi ho sakte (melos ke `cli_util` se takraav) → icons global tool se, splash `tool/brand_splash.dart` se.
- Host tests mein plugins nahi hote: `configureDependencies` ko database, preferences, connectivity, notifier, installedVersion de kar chalao (dekho `test/app/app_flow_test.dart`). Spinner ho to `pumpAndSettle` atak jata hai — `settle()` loop use karo.
- Windows par atka `flutter_tester` sqlite3.dll lock kar deta hai → process band karo.
- Commit messages: `git commit -F <file>` (PowerShell here-string masla).
- PowerShell `Set-Content`/`Out-File` UTF-8 BOM likhte hain — `.fvmrc`/JSON ke liye BOM nahi chahiye (CI toot jata hai).
- `material_ui` ke saath translations `appLocalizationsDelegates` (lib/l10n/l10n.dart) se do, generated list se nahi — warna Urdu nahi khulti.
- iOS par Podfile nahi (Swift Package Manager) — Podfile wali plugin settings (permission_handler macros) kaam nahi karengi.
- Code / docs / commits mein kisi client ka naam nahi.

## Ghar / naye PC par kaam shuru (sab se pehle)
1. `git pull` (main), phir root mein `flutter pub get`.
2. `dart run melos run check --no-select` — fingerprint/face wala commit (`ca1198f`) bina poore check ke push hua tha. Kuch fail ho to pehle wahi theek karo.
3. GitHub Actions par `0d82316` (v0.5.0) aur `ca1198f` ke CI runs dekho (Windows job soft fail hai, baqi green hone chahiye).

## Agle groups (owner se poochh kar, ek ek kar ke)
- Group 1 (mock server, developer menu, widget catalog) — ho gaya (v0.5.0).
- Group 2 — release aur store: Fastlane / Actions se Play internal + TestFlight upload, Android in-app update (Play), Shorebird code push (opt-in).
- Group 3 — security (opt-in): Dio certificate pinning (env se on/off), root/jailbreak check (interface + default "kuch nahi").
- Group 4 — UI wala tha (dynamic color, 200% font test, network image cache, tablet layout). Owner ne kaha boilerplate mein UI nahi — is liye sirf logic/interface wala hissa ho sakta hai, ya chhor do; pehle poochho.

## Baqi (agla kaam)
- App ko asal phone / emulator par chala kar nahi dekha; iOS build check nahi hui (Mac nahi).
- In-app purchases: sirf interface (`Billing`); `in_app_purchase` adapter + paywall jab koi app beche — store accounts + server verify chahiye.
- iOS Universal Links opt-in (Associated Domains capability chahiye).
- macOS / Linux build check nahi hui (Mac/Linux nahi). Windows build CI (`build-windows`, `windows-2022`, soft fail — `windows-latest` par ATL na hone se fail hua tha) mein; is PC par Visual Studio mein "C++ ATL" component nahi, is liye local Windows build fail (`atlbase.h`).
- workmanager_android abhi purana Kotlin Gradle Plugin use karta hai (Flutter warning) — naya version aaye to update.
