# Starting a new app from the template

Target: from clone to a running branded app in under an hour.

## 1. Copy

```bash
git clone <this-repository-url> my_product
cd my_product
git remote remove origin      # it is your product now
```

Keep `packages/` as they are. Rename the app folder if you like
(`apps/template_app` → `apps/my_product`) and update the path in the root
`pubspec.yaml` `workspace:` list.

## 2. Identity

| What | Where |
|---|---|
| Dart package name | `apps/<app>/pubspec.yaml` → `name:` (then fix `package:template_app/` imports in `test/`) |
| Android id | `android/app/build.gradle.kts` → `applicationId`, `namespace` |
| iOS bundle id | Xcode → Runner → Signing & Capabilities |
| Display name | `env/*.json` → `APP_NAME`, and `appTitle` in the ARB files |
| Brand color | `lib/app/app.dart` → `AppTheme(seedColor: …)` |
| Icon & splash | add `flutter_launcher_icons` / `flutter_native_splash` configs |

## 3. Data mode

Pick one in `env/prod.json` ([data-modes.md](data-modes.md)). Start `offline`
unless you truly need a server — you can switch later without migrations.

## 4. Features

- Keep `settings`, delete `notes` once you have your own first feature (it is
  only a reference).
- Generate each feature with `mason make feature` ([new-feature.md](new-feature.md)).

## 5. Release checklist

- [ ] `dart run melos run check --no-select` is green
- [ ] Tested on a real low-end Android phone, airplane mode on
- [ ] Urdu / RTL screens checked
- [ ] Release build with obfuscation:
      `flutter build appbundle --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols`
- [ ] Keystore and `key.properties` stored outside git
- [ ] Privacy policy and store listing ready
- [ ] Everything in [store compliance](store-compliance.md) replaced and filled in
- [ ] `DEEP_LINK_HOST` / `APP_STORE_ID` set, or the review module removed
- [ ] Desktop folders (`windows/`, `macos/`, `linux/`) deleted if the app is mobile-only
