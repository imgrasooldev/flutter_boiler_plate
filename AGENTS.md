# AGENTS.md

Rules for anyone — human or AI — changing this repository. Read
`docs/architecture.md` once before your first change.

## Before writing code

1. Look at `apps/template_app/lib/features/notes/` — it is the reference
   implementation. New code follows its shape and naming.
2. Search `packages/kit_ui` before creating a widget, and `packages/kit_*`
   before creating a helper. Reuse beats new code.
3. New features start from the brick: `mason make feature`.

## Hard rules

- **Dependency direction:** presentation → domain ← data. `domain/` imports
  only `kit_core`, `equatable` and other domain files. No Flutter, Drift, Dio
  or JSON in `domain/`.
- **No cross-feature imports.** `features/a` never imports `features/b`.
  Cooperation goes through an interface wired in `lib/app/`.
- **Repositories return `Result<T>`**, never throw, never return null for
  "not found" (use `NotFoundFailure`).
- **The UI reads from the local database stream** in every data mode.
- **Only the module file chooses implementations** per `DataMode`.
- **No server dependency in offline features** unless explicitly requested.
- **Ids:** `IdGenerator` (UUID v7). **Time:** `Clock.nowUtc()`. Never
  `DateTime.now()` or `Uuid()` directly in features.
- **Text:** every user-visible string goes in `lib/l10n/arb/*.arb`.
- **Styling:** spacing from `Space`, radius from `Corners`, colors from
  `context.colors`. No hex colors or magic numbers in features.
- **Material import:** `package:material_ui/material_ui.dart` (not
  `package:flutter/material.dart`, deprecated since Flutter 3.47).
- **Secrets:** never in code or env files committed to git.
- **Generated files** (`*.g.dart`, `l10n/gen/`) are committed; regenerate,
  never hand-edit.

## Naming

| Thing | Pattern | Example |
|---|---|---|
| Entity | noun | `Note` |
| Input / validation | `<Entity>Draft` | `NoteDraft` |
| Repository interface | `<Entity>Repository` | `NoteRepository` |
| Implementation | `<Strategy><Entity>Repository` | `LocalFirstNoteRepository` |
| Drift table / row | plural / `<Entity>Row` | `Notes` / `NoteRow` |
| DTO | `<Entity>Dto` | `NoteDto` |
| Cubit / Bloc | `<Screen>Cubit` / `<Screen>Bloc` | `NotesCubit`, `NoteEditorBloc` |
| Events | `<Bloc><PastTense>` | `NoteEditorSaved` |
| Routes | `<Feature>Routes` constants | `NotesRoutes.edit(id)` |

## Done means

```sh
dart run melos check     # format + analyze (zero issues) + all tests
```

A change is not finished until this passes and new behaviour has tests:
repository (in-memory DB), bloc/cubit (`bloc_test`), and widget states.
