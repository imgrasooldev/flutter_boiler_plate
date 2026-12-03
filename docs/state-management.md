# State management

Flutter Kit uses [`flutter_bloc`](https://bloclibrary.dev). Two shapes, one
rule set.

## Cubit or Bloc?

| Pick | When | Example |
|---|---|---|
| **Cubit** | Methods map 1:1 to state changes; no timing rules | `NotesCubit` — start, search, refresh, delete |
| **Bloc** | Events need concurrency control (debounce, drop, restart, queue) | `NoteEditorBloc` — `droppable()` save so 5 taps = 1 save |

Default to Cubit. Promote to Bloc when you need a transformer.

| Transformer (`bloc_concurrency`) | Use for |
|---|---|
| `droppable()` | Submit / save / delete — ignore taps while busy |
| `restartable()` | Search-as-you-type, latest wins |
| `sequential()` | Order matters (queued writes) |
| default (concurrent) | Independent events like text changes |

## State shape

```dart
enum NotesStatus { loading, ready, failure }

class NotesState extends Equatable {
  const new({
    this.status = NotesStatus.loading,
    this.notes = const [],
    this.query = '',
    this.failure,          // one-off: shown once by a BlocListener
  });
  …
}
```

- Immutable, `Equatable`, with an explicit `status` enum — never a pile of
  booleans.
- Derived values are getters (`isEmpty`, `isSearching`), not stored fields.
- `failure` is cleared on the next `copyWith` (it is not carried over), so the
  same error shows again if it happens again.

## Reading state in widgets

```dart
// Rebuild on every change:
final state = context.watch<NotesCubit>().state;

// Rebuild on part of the state:
final count = context.select((NotesCubit c) => c.state.notes.length);

// One-off effects (snackbar, navigation) — never in build():
BlocListener<NotesCubit, NotesState>(
  listenWhen: (prev, next) => next.failure != null && prev.failure != next.failure,
  listener: (context, state) => context.showMessage(state.failure!.localized(context.l10n), isError: true),
  child: …,
)
```

Pattern matching keeps screens readable:

```dart
final Widget content = switch (state) {
  NotesState(status: NotesStatus.loading) => const LoadingView(),
  NotesState(isEmpty: true, isSearching: true) => EmptyView(title: l10n.notesNoResults),
  NotesState(isEmpty: true) => EmptyView(title: l10n.notesEmptyTitle),
  NotesState(:final notes) => NotesList(notes),
};
```

## Lifetimes

| Scope | Register as | Provided |
|---|---|---|
| Screen | `registerFactory` | `BlocProvider(create: (_) => di<NotesCubit>()..start())` in the route |
| App-wide (theme, session) | `registerLazySingleton` | `BlocProvider.value` above `MaterialApp` |

Blocs get repositories via their constructor; they never call `di` themselves.
Streams are cancelled in `close()`.

## Testing

Every bloc/cubit gets `bloc_test` coverage for success, failure and
concurrency. See [testing.md](testing.md).
