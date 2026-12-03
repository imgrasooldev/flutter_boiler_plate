# Contributing

Read [AGENTS.md](AGENTS.md) first — the rules there apply to every change.

## Workflow

1. Branch from `main`: `feature/<short-name>` or `fix/<short-name>`.
2. Make the change, with tests.
3. `dart run melos run check --no-select` must be green.
4. Open a pull request; CI runs the same checks plus a secret scan.

## Commits

[Conventional Commits](https://www.conventionalcommits.org):

```text
feat(kit_sync): add ServerWins conflict policy
fix(notes): keep search query after refresh
docs: explain hybrid initial upload
```

## Changing a package

Packages under `packages/` are shared by every app built from this kit.

- Keep the public API small; export only through the package's barrel file.
- Bump `version:` in its `pubspec.yaml` (semver: breaking change → major).
- Add a line to [CHANGELOG.md](CHANGELOG.md).
- A package may only depend on packages to its left:
  `kit_core ← kit_sync ← kit_network / kit_data ← kit_ui / kit_app ← apps`.

## Generated code

Never hand-edit `*.g.dart` or `lib/l10n/gen/`. Regenerate and commit:

```bash
cd apps/template_app
dart run build_runner build
flutter gen-l10n
```
