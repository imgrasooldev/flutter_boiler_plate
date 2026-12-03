# template_app

The app every product starts from. It contains two features:

| Feature | Shows |
|---|---|
| `features/notes` ⭐ | The reference pattern: entity + draft validation, local and remote sources, three repository strategies, sync adapter, Cubit list, Bloc editor with `droppable()`, routes, module |
| `features/settings` | App-wide state (theme, language) and the sync status card |

```bash
flutter run --dart-define-from-file=env/dev.json       # offline
flutter run --dart-define-from-file=env/staging.json   # hybrid
```

## Where things live

```text
lib/
├── main.dart                 bootstrap + config
├── app/                      composition root — the only code that knows every feature
│   ├── app.dart              MaterialApp.router, theme, locale
│   ├── app_modules.dart      the list of features
│   ├── di/injector.dart      services per DataMode
│   ├── router/               tabs + routes built from modules
│   └── database/             AppDatabase (Drift)
├── features/<name>/          domain · data · presentation · <name>_module.dart
├── shared/                   cross-feature presentation helpers
└── l10n/                     ARB files (en, ur) + generated code
```

Start a real product from here: [docs/new-app.md](../../docs/new-app.md).
