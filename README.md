<div align="center">

# Flutter Kit

**One architecture. Three data modes. Every app you will ever ship.**

A production-grade Flutter boilerplate for building **offline**, **online** and
**hybrid (offline-first with sync)** apps from the same codebase — with clean
architecture, typed errors, a real sync engine, a design system, Urdu/English
localisation and a feature generator.

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart)
![Architecture](https://img.shields.io/badge/architecture-clean%20%2B%20feature--first-6E40C9)
![State](https://img.shields.io/badge/state-BLoC%20%2F%20Cubit-13B9FD)
![Database](https://img.shields.io/badge/database-Drift%20(SQLite)-003B57)
![Lints](https://img.shields.io/badge/lints-very__good__analysis-success)

[Why](#why-flutter-kit) ·
[Quick start](#quick-start) ·
[Data modes](#the-big-idea-three-data-modes-one-codebase) ·
[Architecture](#architecture-at-a-glance) ·
[Packages](#the-packages) ·
[Add a feature](#add-a-feature-in-60-seconds) ·
[Docs](#documentation)

</div>

---

## Why Flutter Kit?

Most boilerplates give you folders. Flutter Kit gives you **decisions** — the
ones that usually cost a week per app and a rewrite when the app grows:

| Problem you will hit | What Flutter Kit already does |
|---|---|
| "This app must work without internet." | Local-first by default. The UI only ever reads from SQLite. |
| "Now we need a server and multiple devices." | Flip `DATA_MODE` to `hybrid`. An outbox + sync engine is already there. No screen changes. |
| "The app crashed with a `DioException` in a widget." | Repositories return `Result<T>`; every error is a typed, sealed `Failure`. |
| "User tapped Save three times; we got three records." | Events use `droppable()`; buttons have a built-in loading lock. |
| "Two devices edited the same record." | Per-entity `ConflictPolicy`; unsynced local edits are never silently overwritten. |
| "Dates are off by five hours." | `Clock.nowUtc()` everywhere; Drift stores ISO-8601 UTC. Covered by tests. |
| "Every new feature looks different." | `mason make feature` generates the same layered shape every time. |
| "New developer / AI agent broke the architecture." | `AGENTS.md` + strict lints + CI make the rules enforceable. |

---

## Quick start

```bash
git clone <this-repository-url> my_app
cd my_app

fvm use                          # pins Flutter 3.50.1 (see .fvmrc) — or use your global Flutter
flutter pub get                  # one command resolves the whole workspace

cd apps/template_app
flutter run --dart-define-from-file=env/dev.json
```

Verify everything — format, analyze, test — in one command:

```bash
dart run melos run check --no-select
```

> **Requirements:** Flutter ≥ 3.50, Dart ≥ 3.14. Android, iOS and desktop work
> out of the box; web needs two SQLite WASM files (see
> [docs/database.md](docs/database.md#web)).

---

## The big idea: three data modes, one codebase

```mermaid
flowchart LR
    UI["Widgets"] --> B["Bloc / Cubit"]
    B --> R{{"Repository<br/>(interface)"}}

    R -- offline --> LF1["LocalFirstRepository<br/>+ ChangeRecorder.none"]
    R -- hybrid --> LF2["LocalFirstRepository<br/>+ OutboxChangeRecorder"]
    R -- online --> RF["RemoteFirstRepository"]

    LF1 --> DB[("Drift / SQLite")]
    LF2 --> DB
    LF2 --> OB[("Outbox")]
    RF --> API["REST API"]
    RF --> DB

    OB --> SE["SyncEngine"] <--> API
    SE --> DB
    DB -. "live stream" .-> B
```

**The UI always reads from the local database.** What changes per mode is only
*how data gets into that database* — and that decision lives in exactly **one
file per feature** (its module).

| `DATA_MODE` | Server | Source of truth | Works offline | Typical apps |
|---|---|---|---|---|
| `offline` | none | device | ✅ fully | utilities, trackers, calculators, journals |
| `online` | required | server | 📖 read-only cache | dashboards, admin panels, live multi-user |
| `hybrid` | optional | device, synced | ✅ fully, syncs later | POS, field work, notes, inventory |

Switch modes by editing one value:

```json
// apps/template_app/env/dev.json
{
  "APP_NAME": "Flutter Kit Dev",
  "APP_ENV": "development",
  "DATA_MODE": "offline",
  "API_BASE_URL": ""
}
```

Because every record — even in offline apps — already has a device-generated
UUID v7, UTC timestamps, a soft-delete tombstone and a version column, **an
offline app can become hybrid later without a data migration.**

---

## Architecture at a glance

```mermaid
flowchart TB
    subgraph APP["apps/template_app"]
        direction TB
        CR["lib/app — composition root<br/>DI · router · database · module list"]
        subgraph F["lib/features/(any feature)"]
            P["presentation<br/>pages · widgets · blocs"]
            D["domain<br/>entities · validation · repository interfaces"]
            DA["data<br/>tables · DTOs · sources · repositories · sync adapters"]
            P --> D
            DA --> D
        end
        CR --> F
    end

    subgraph KIT["packages/"]
        CORE["kit_core<br/>pure Dart"]
        SYNC["kit_sync<br/>pure Dart"]
        NET["kit_network"]
        DATA["kit_data"]
        UIK["kit_ui"]
        APPK["kit_app"]
    end

    D --> CORE
    DA --> DATA & NET & SYNC
    P --> UIK
    CR --> APPK
```

**Rules that keep it clean** (enforced by review, lints and CI):

- Dependencies point inward: `presentation → domain ← data`.
- `domain/` is pure Dart — no Flutter, Drift, Dio or JSON.
- Features never import each other; cooperation is wired in `lib/app/`.
- Repositories return `Result<T>` and never throw.
- Only the feature's **module** chooses implementations per data mode.

Full explanation: [docs/architecture.md](docs/architecture.md).

---

## Repository layout

```text
./
├── packages/                    reusable, versioned building blocks
│   ├── kit_core/                Result, Failure, AppConfig, DataMode, Clock, IdGenerator, logging
│   ├── kit_sync/                outbox, SyncEngine, conflict policies, retry/backoff
│   ├── kit_network/             Dio ApiClient → Result, error mapping, HTTP sync transport
│   ├── kit_data/                Drift connection, SyncColumns, durable outbox, prefs, secure tokens
│   ├── kit_ui/                  design tokens, Material 3 theme, shared widgets
│   └── kit_app/                 FeatureModule, bootstrap, BlocObserver
├── apps/
│   ├── template_app/            the app you copy for every new product
│   │   ├── env/                 dev / staging / prod configuration
│   │   ├── lib/app/             composition root (DI, router, database, modules)
│   │   ├── lib/features/notes/  ⭐ reference feature — read this first
│   │   ├── lib/features/settings/
│   │   ├── lib/l10n/            English + Urdu (RTL)
│   │   └── test/                repository, bloc and widget tests
│   └── catalog/                 Widgetbook of every kit_ui widget
├── bricks/                      Mason generators: feature, feature_test
├── docs/                        architecture, sync protocol, database, testing…
├── .github/workflows/ci.yaml    format · generated-code check · analyze · test · secret scan
├── AGENTS.md                    rules for humans and AI agents
└── pubspec.yaml                 pub workspace + melos scripts
```

---

## The packages

| Package | Depends on Flutter? | What you get |
|---|:-:|---|
| [`kit_core`](packages/kit_core) | ❌ | `Result<T>` (`Ok`/`Err`), sealed `Failure` hierarchy, `AppConfig` from `--dart-define-from-file`, `DataMode`, `Clock`, UUID v7 `IdGenerator`, redacting `AppLogger`, `TokenStore` |
| [`kit_sync`](packages/kit_sync) | ❌ | `SyncEngine` (push → pull, single-flight, auto-sync), `OutboxStore`, `ChangeRecorder`, `ConflictPolicy` (`ClientWinsWhilePending`, `LastWriteWins`, `ServerWins`), `RetryPolicy` with jitter |
| [`kit_network`](packages/kit_network) | ❌ | `ApiClient` (typed `get/post/put/delete` → `Result`), `mapDioError` (Laravel, FastAPI, Django field errors), `readPage`, `AuthInterceptor`, `HttpSyncTransport` |
| [`kit_data`](packages/kit_data) | ✅ | `openAppDatabase` (mobile, desktop, web), `SyncColumns` table mixin, `DriftOutboxStore`, `DriftCursorStore`, `PreferencesStore`, `SecureTokenStore` |
| [`kit_ui`](packages/kit_ui) | ✅ | `Space`/`Corners`/`WindowSize` tokens, `AppTheme` from one seed color, `AppButton` (loading lock), `AppTextField`, `LoadingView`/`EmptyView`/`ErrorView`, `confirm()` dialog, `context.colors/text/showMessage` |
| [`kit_app`](packages/kit_app) | ✅ | `FeatureModule` contract, `ShellDestination`, `bootstrap()` with global error capture, `AppBlocObserver` |

Each package has its own README with examples.

---

## A taste of the code

**Repositories return results, not exceptions:**

```dart
final result = await repository.saveNote(draft);

switch (result) {
  case Ok(value: final note):
    emit(state.copyWith(status: NoteEditorStatus.saved, noteId: note.id));
  case Err(failure: ValidationFailure(:final fieldErrors)):
    emit(state.copyWith(status: NoteEditorStatus.editing, fieldErrors: fieldErrors));
  case Err(:final failure):
    emit(state.copyWith(status: NoteEditorStatus.editing, failure: failure));
}
```

**A feature is a module — the app is a list of modules:**

```dart
const List<FeatureModule> appModules = [NotesModule(), SettingsModule()];
```

**The only place a data mode is decided:**

```dart
di.registerLazySingleton<NoteRepository>(
  () => switch (config.dataMode) {
    DataMode.online => RemoteFirstNoteRepository(local: di(), remote: NoteRemoteSource(di()), ids: di(), clock: di()),
    DataMode.offline || DataMode.hybrid => LocalFirstNoteRepository(local: di(), changes: di(), ids: di(), clock: di()),
  },
);
```

**Every failure has a translated message — enforced by the compiler:**

```dart
extension FailureMessageX on Failure {
  String localized(AppLocalizations l10n) => switch (this) {
    NetworkFailure(kind: NetworkFailureKind.offline) => l10n.errorOffline,
    NetworkFailure() => l10n.errorServer,
    ValidationFailure() => l10n.errorValidation,
    // …sealed: adding a new Failure type breaks the build until handled
  };
}
```

---

## Add a feature in 60 seconds

```bash
dart pub global activate mason_cli && mason get

mason make feature      --name expense --plural expenses -o apps/template_app/lib/features
mason make feature_test --name expense --plural expenses -o apps/template_app/test/features
```

Then three one-line edits — add `ExpensesModule()` to `app_modules.dart`, add
`Expenses` to the database's `tables`, bump `schemaVersion` — and:

```bash
dart run build_runner build
flutter test
```

You get domain, data, presentation, a module with routing and a bottom-nav tab,
and passing repository tests. Walkthrough: [docs/new-feature.md](docs/new-feature.md).

---

## What's inside

<table>
<tr><td valign="top">

**Architecture**
- Feature-first + pragmatic clean architecture
- Pub workspace monorepo + Melos 8
- `FeatureModule` composition
- `get_it` DI, constructor injection only
- `go_router` 18 with stateful tabs
- Adaptive shell: bottom bar ↔ side rail

</td><td valign="top">

**Data**
- Drift (SQLite) with reactive streams
- UUID v7 ids, UTC everywhere, soft deletes
- Durable outbox in the same transaction
- Cursor-based incremental pull
- Conflict policies per entity
- Schema snapshots + migration tests

</td><td valign="top">

**Quality**
- `very_good_analysis` 11, strict casts/inference
- Typed `Result` + sealed `Failure`
- `bloc_test`, `mocktail`, in-memory DB tests
- CI: format, generated-code drift, analyze, test
- Secret scanning (gitleaks)
- `AGENTS.md` for AI-assisted development

</td></tr>
<tr><td valign="top">

**UI**
- Material 3 via `package:material_ui`
- One seed color re-brands the app
- Light / dark / system theme
- Design tokens, no magic numbers
- Loading / empty / error views

</td><td valign="top">

**i18n & a11y**
- English + Urdu (RTL) from day one
- In-app language switch, persisted
- ICU plurals and date formats
- Semantics on shared widgets
- Text-scaling-safe layouts

</td><td valign="top">

**Operations**
- `--dart-define-from-file` environments
- Global error capture (Flutter, async, bloc)
- Pluggable crash reporter
- Log redaction of tokens/passwords
- Secure token storage
- Remote config + forced update
- Screen analytics (pluggable)

</td></tr>
<tr><td valign="top">

**Per-mode modules**
- Onboarding (all modes)
- Sign-in + route guard (online / hybrid)
- Backup & restore (offline)

</td><td valign="top">

**Connectivity**
- Offline banner (online / hybrid)
- Sync the moment you reconnect
- Cached session opens offline

</td><td valign="top">

**Settings plug-ins**
- Modules add their own tiles
- Settings imports no feature
- Account, sync, backup cards

</td></tr>
</table>

---

## Documentation

| Guide | Read it when |
|---|---|
| [Getting started](docs/getting-started.md) | Setting up a machine or cloning for a new app |
| [Architecture](docs/architecture.md) | Before your first change |
| [Data modes](docs/data-modes.md) | Choosing offline / online / hybrid, or switching later |
| [Adding a feature](docs/new-feature.md) | Every new screen or entity |
| [State management](docs/state-management.md) | Writing a Bloc or Cubit |
| [Database](docs/database.md) | Adding tables, migrations, web support |
| [App services](docs/app-services.md) | Sign-in, onboarding, offline banner, remote config, force update, backup, app lock, paging |
| [Backend contract](docs/backend-contract.md) | Writing the server — Laravel, FastAPI, Django or anything else |
| [Notifications](docs/notifications.md) | Local reminders, adding FCM / OneSignal push |
| [Background sync](docs/background-sync.md) | Hybrid apps syncing while closed |
| [Operations](docs/operations.md) | Environments, icons, versions, signing, CI/CD, crash reporting |
| [Sync protocol](docs/sync-protocol.md) | Building the backend for hybrid apps |
| [Developer tools](docs/developer-tools.md) | Running without a backend (mock server), the developer menu, the widget catalog |
| [Testing](docs/testing.md) | Repository, bloc, widget, golden and accessibility tests; coverage |
| [Security](docs/security.md) | Tokens, refresh, database encryption, screenshot blocking, obfuscation |
| [Store compliance](docs/store-compliance.md) | Before the first release: account deletion, privacy manifest, consent |
| [Permissions](docs/permissions.md) | Asking for camera, location, notifications the store-friendly way |
| [Deep links](docs/deep-links.md) | https links that open a page in the app |
| [In-app purchases](docs/billing.md) | Selling subscriptions or unlocks, with server verification |
| [Design system](docs/design-system.md) | Building UI, theming, re-branding |
| [Starting a new app](docs/new-app.md) | Turning the template into a real product |
| [AGENTS.md](AGENTS.md) | Rules for every contributor, human or AI |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Branches, commits, versioning packages |

---

## Roadmap

- [x] Core architecture, DI, routing, theme, localisation
- [x] Offline / online / hybrid data modes with sync engine
- [x] Feature generator (Mason) and CI
- [x] Backend-agnostic API layer (Laravel, FastAPI, Django error and paging formats)
- [x] App lock, local notifications, push interface, background sync
- [x] Paging helpers, crash-reporter hook
- [x] App icons / splash script, env-based app ids, version bump, release CI
- [x] Integration test on an Android emulator in CI
- [x] Backup & restore (export/import with schema-version checks)
- [x] Sign-in with route guard, offline banner, sync on reconnect
- [x] Remote config, feature flags, forced / optional update
- [x] Onboarding module and screen analytics
- [ ] In-app purchases / entitlements module (`kit_billing`)

---

<div align="center">

Built to be copied. Read [`features/notes`](apps/template_app/lib/features/notes) once — every other feature looks the same.

</div>
