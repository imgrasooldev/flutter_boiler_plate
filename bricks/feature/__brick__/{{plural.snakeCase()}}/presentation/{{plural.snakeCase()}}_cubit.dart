import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../domain/entities/{{name.snakeCase()}}.dart';
import '../domain/entities/{{name.snakeCase()}}_draft.dart';
import '../domain/repositories/{{name.snakeCase()}}_repository.dart';

enum {{plural.pascalCase()}}Status { loading, ready }

class {{plural.pascalCase()}}State extends Equatable {
  const new({
    this.status = {{plural.pascalCase()}}Status.loading,
    this.items = const [],
    this.failure,
  });

  final {{plural.pascalCase()}}Status status;
  final List<{{name.pascalCase()}}> items;
  final Failure? failure;

  {{plural.pascalCase()}}State copyWith({
    {{plural.pascalCase()}}Status? status,
    List<{{name.pascalCase()}}>? items,
    Failure? failure,
  }) => {{plural.pascalCase()}}State(
    status: status ?? this.status,
    items: items ?? this.items,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, items, failure];
}

class {{plural.pascalCase()}}Cubit extends Cubit<{{plural.pascalCase()}}State> {
  new(this._repository) : super(const {{plural.pascalCase()}}State());

  final {{name.pascalCase()}}Repository _repository;
  StreamSubscription<List<{{name.pascalCase()}}>>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _repository.watchAll().listen(
      (items) => emit(state.copyWith(status: {{plural.pascalCase()}}Status.ready, items: items)),
    );
  }

  Future<void> add(String title) async {
    final result = await _repository.save({{name.pascalCase()}}Draft(title: title));
    if (result case Err(:final failure)) emit(state.copyWith(failure: failure));
  }

  Future<void> delete(String id) async {
    final result = await _repository.delete(id);
    if (result case Err(:final failure)) emit(state.copyWith(failure: failure));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
