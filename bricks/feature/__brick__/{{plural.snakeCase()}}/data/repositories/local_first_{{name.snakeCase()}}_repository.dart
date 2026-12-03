import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';

import '../../domain/entities/{{name.snakeCase()}}.dart';
import '../../domain/entities/{{name.snakeCase()}}_draft.dart';
import '../../domain/repositories/{{name.snakeCase()}}_repository.dart';
import '../local/{{name.snakeCase()}}_local_source.dart';

/// Offline + hybrid. See `LocalFirstNoteRepository` for the full pattern.
class LocalFirst{{name.pascalCase()}}Repository implements {{name.pascalCase()}}Repository {
  new({
    required this._local,
    required this._changes,
    required this._ids,
    required this._clock,
    this._sync,
  });

  static const entityType = '{{plural.snakeCase()}}';

  final {{name.pascalCase()}}LocalSource _local;
  final ChangeRecorder _changes;
  final IdGenerator _ids;
  final Clock _clock;
  final SyncRequester? _sync;

  @override
  Stream<List<{{name.pascalCase()}}>> watchAll() => _local.watchAll();

  @override
  Future<Result<{{name.pascalCase()}}>> save({{name.pascalCase()}}Draft draft) async {
    if (draft.validate() case final failure?) return Result.err(failure);

    final result = await _storage(() async {
      final now = _clock.nowUtc();
      final existing = draft.isNew ? null : await _local.findById(draft.id!);
      final item =
          existing?.copyWith(title: draft.title.trim(), updatedAt: now) ??
          {{name.pascalCase()}}(
            id: _ids.newId(),
            title: draft.title.trim(),
            createdAt: now,
            updatedAt: now,
          );

      await _local.transaction(() async {
        await _local.upsert(item);
        await _changes.record(
          entityType: entityType,
          entityId: item.id,
          operation: SyncOperation.upsert,
          payload: {
            'id': item.id,
            'title': item.title,
            'created_at': item.createdAt.toIso8601String(),
            'updated_at': item.updatedAt.toIso8601String(),
          },
        );
      });
      return item;
    });

    if (result.isOk) _sync?.requestSync();
    return result;
  }

  @override
  Future<Result<void>> delete(String id) async {
    final now = _clock.nowUtc();
    final result = await _storage(
      () => _local.transaction(() async {
        await _local.markDeleted(id, now);
        await _changes.record(
          entityType: entityType,
          entityId: id,
          operation: SyncOperation.delete,
          payload: {'id': id, 'deleted_at': now.toIso8601String()},
        );
      }),
    );
    if (result.isOk) _sync?.requestSync();
    return result;
  }

  Future<Result<T>> _storage<T>(Future<T> Function() action) => guard(
    action,
    onError: (error, stackTrace) =>
        StorageFailure(cause: error, stackTrace: stackTrace),
  );
}
