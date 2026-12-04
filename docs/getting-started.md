# Getting started

## 1. Tools

| Tool | Version | Why |
|---|---|---|
| Flutter | 3.50.1 (pinned in `.fvmrc`) | SDK |
| Dart | 3.14 (ships with Flutter) | `new(...)` constructors, null-aware elements |
| [FVM](https://fvm.app) | optional, recommended | Same Flutter version on every machine |
| [Mason CLI](https://pub.dev/packages/mason_cli) | 0.1.x | Feature generator |
| Android Studio / Xcode | latest | Platform builds |
| Visual Studio 2022 (optional) | latest | Windows desktop builds — workload "Desktop development with C++" **plus the "C++ ATL" component** (plugins need `atlbase.h`) |

```bash
dart pub global activate fvm        # optional
dart pub global activate mason_cli
```

## 2. Install

```bash
fvm use               # or skip if your global Flutter is 3.50+
flutter pub get       # resolves all 8 workspace packages at once
mason get             # registers the bricks
```

## 3. Run

```bash
cd apps/template_app
flutter run --dart-define-from-file=env/dev.json
```

No backend yet? `env/mock.json` runs the hybrid app (sign-in, sync) against
the built-in mock server — see [Developer tools](developer-tools.md).

VS Code users: open the repo root and pick **App · dev** or **App · staging
(hybrid)** from the Run panel — `.vscode/launch.json` is included.

## 4. Verify

```bash
dart run melos run check --no-select   # format + analyze + every test
```

Individual scripts:

| Command | Does |
|---|---|
| `dart run melos run analyze --no-select` | `flutter analyze` over the whole repo |
| `dart run melos run test --no-select` | tests in every package with a `test/` folder |
| `dart run melos run format --no-select` | formats `packages/` and `apps/` |
| `dart run melos run gen --no-select` | Drift code generation |

## 5. Environments

Each file in `apps/template_app/env/` is one build configuration:

| Key | Meaning | Example |
|---|---|---|
| `APP_NAME` | Display name (dev builds can differ) | `Flutter Kit Dev` |
| `APP_ENV` | `development` · `staging` · `production` | `staging` |
| `DATA_MODE` | `offline` · `online` · `hybrid` | `hybrid` |
| `API_BASE_URL` | Required for `online` / `hybrid` | `https://api.example.com` |

Values are compiled in with `--dart-define-from-file` and read once by
`AppConfig.fromEnvironment()`. Put machine-specific overrides in
`env/*.local.json` — those are git-ignored.

**Never put secrets here.** Anything in a Flutter build can be extracted from
the app. Private keys belong on your server.

## 6. Code generation

Generated files are committed so the repo analyses cleanly right after clone.
Regenerate after changing tables or ARB files:

```bash
cd apps/template_app
dart run build_runner build   # Drift
flutter gen-l10n              # translations
```

CI fails if generated files are out of date.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `resolution: workspace` error | Run `flutter pub get` from the **repo root**, not inside a package |
| `'package:flutter/material.dart' is deprecated` | Import `package:material_ui/material_ui.dart` |
| Drift `*.g.dart` missing / stale | `dart run build_runner build` in `apps/template_app` |
| Web: `sqlite3.wasm` 404 | See [database.md → Web](database.md#web) |
| `online and hybrid modes need an apiBaseUrl` | Set `API_BASE_URL` in the env file |
