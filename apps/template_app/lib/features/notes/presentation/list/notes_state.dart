import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

import '../../domain/entities/note.dart';

enum NotesStatus { loading, ready, failure }

class NotesState extends Equatable {
  const new({
    this.status = NotesStatus.loading,
    this.notes = const [],
    this.query = '',
    this.isRefreshing = false,
    this.failure,
  });

  final NotesStatus status;
  final List<Note> notes;
  final String query;
  final bool isRefreshing;

  /// Last failure, shown once as a message. A new failure is a new object, so
  /// `BlocListener` fires again even for the same kind of error.
  final Failure? failure;

  bool get isEmpty => status == NotesStatus.ready && notes.isEmpty;
  bool get isSearching => query.isNotEmpty;

  NotesState copyWith({
    NotesStatus? status,
    List<Note>? notes,
    String? query,
    bool? isRefreshing,
    Failure? failure,
  }) => NotesState(
    status: status ?? this.status,
    notes: notes ?? this.notes,
    query: query ?? this.query,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, notes, query, isRefreshing, failure];
}
