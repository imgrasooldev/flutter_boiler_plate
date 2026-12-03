# Adding a feature

## 1. Generate

```sh
dart pub global activate mason_cli
mason get
mason make feature --name expense --plural expenses -o apps/template_app/lib/features
mason make feature_test --name expense --plural expenses -o apps/template_app/test/features
```

This creates the full `domain / data / presentation` skeleton, a module and a
repository test — following the same pattern as `features/notes`.

## 2. Wire (three lines)

1. `lib/app/app_modules.dart` → add `ExpenseModule()`.
2. `lib/app/database/app_database.dart` → add `Expenses` to `tables`, bump
   `schemaVersion`, add the `onUpgrade` step.
3. Add the strings the feature uses to `lib/l10n/arb/app_en.arb` (and
   `app_ur.arb`), then `flutter gen-l10n`.

```sh
dart run build_runner build
flutter test
```

## 3. Shape it

- Add fields to the entity, the table, the DTO — in that order.
- Put validation in the draft class (domain), not in widgets.
- Online mode? Add a `RemoteFirst…Repository` and switch on `config.dataMode`
  in the module, exactly like `NotesModule`.
- Hybrid mode? Add a `…SyncAdapter` and return it from `syncAdapters()`.

## Definition of done

- [ ] `dart run melos check` passes (format, analyze, test)
- [ ] Repository test against an in-memory database
- [ ] Bloc/cubit test for success and failure paths
- [ ] Widget test for empty / loading / error states
- [ ] All user-visible text in ARB files (English + Urdu)
- [ ] Works with `DATA_MODE=offline` and airplane mode on
