import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import 'notes_state.dart';

/// Notes list. A Cubit is enough here: no event transformations needed.
///
/// The list is a live database stream, so saving in the editor or a
/// background sync updates this screen with no extra code.
class NotesCubit extends Cubit<NotesState> {
  new(this._repository) : super(const NotesState());

  final NoteRepository _repository;
  StreamSubscription<List<Note>>? _subscription;

  void start() => _watch(query: '');

  void search(String query) {
    if (query.trim() == state.query) return;
    _watch(query: query.trim());
  }

  Future<void> refresh() async {
    if (state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));
    final result = await _repository.refresh();
    emit(state.copyWith(isRefreshing: false, failure: result.failureOrNull));
  }

  Future<void> delete(Note note) async {
    final result = await _repository.deleteNote(note.id);
    if (result case Err(:final failure)) emit(state.copyWith(failure: failure));
  }

  void _watch({required String query}) {
    unawaited(_subscription?.cancel());
    emit(state.copyWith(query: query));
    _subscription = _repository
        .watchNotes(query: query)
        .listen(
          (notes) =>
              emit(state.copyWith(status: NotesStatus.ready, notes: notes)),
          onError: (Object error, StackTrace stackTrace) => emit(
            state.copyWith(
              status: NotesStatus.failure,
              failure: StorageFailure(cause: error, stackTrace: stackTrace),
            ),
          ),
        );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
