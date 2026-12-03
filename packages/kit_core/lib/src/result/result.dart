import 'dart:async';

import 'package:meta/meta.dart';

import '../errors/failure.dart';

/// The outcome of an operation that can fail: either [Ok] or [Err].
///
/// Repositories return `Result` instead of throwing, so callers are forced by
/// the compiler to handle the failure path:
///
/// ```dart
/// final result = await repository.save(note);
/// switch (result) {
///   case Ok():  emit(state.saved());
///   case Err(:final failure): emit(state.failed(failure));
/// }
/// ```
@immutable
sealed class Result<T> {
  const new();

  /// A successful result holding [value].
  const factory ok(T value) = Ok<T>;

  /// A failed result holding [failure].
  const factory err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  /// The value, or `null` when this is an [Err].
  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  /// The failure, or `null` when this is an [Ok].
  Failure? get failureOrNull => switch (this) {
    Ok() => null,
    Err(:final failure) => failure,
  };

  /// Collapses both branches into a single value.
  R fold<R>(R Function(T value) onOk, R Function(Failure failure) onErr) =>
      switch (this) {
        Ok(:final value) => onOk(value),
        Err(:final failure) => onErr(failure),
      };

  /// Transforms the value; a failure passes through untouched.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Result.ok(transform(value)),
    Err(:final failure) => Result.err(failure),
  };

  /// Chains another fallible step; a failure short-circuits the chain.
  Future<Result<R>> andThen<R>(
    FutureOr<Result<R>> Function(T value) next,
  ) async => switch (this) {
    Ok(:final value) => await next(value),
    Err(:final failure) => Result.err(failure),
  };
}

/// Success.
final class Ok<T> extends Result<T> {
  const new(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Ok<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Ok($value)';
}

/// Failure.
final class Err<T> extends Result<T> {
  const new(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) => other is Err<T> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Err($failure)';
}

/// `Result<void>` success, without writing `Result.ok(null)` everywhere.
const Result<void> ok = Ok<void>(null);

/// Runs [action] and turns any thrown error into an [Err].
///
/// Use it at the boundary with infrastructure code (database, plugins) so
/// raw exceptions never leak into blocs or widgets.
Future<Result<T>> guard<T>(
  FutureOr<T> Function() action, {
  Failure Function(Object error, StackTrace stackTrace)? onError,
}) async {
  try {
    return Result.ok(await action());
  } on Object catch (error, stackTrace) {
    final failure =
        onError?.call(error, stackTrace) ??
        UnexpectedFailure(cause: error, stackTrace: stackTrace);
    return Result.err(failure);
  }
}
