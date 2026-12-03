import 'package:kit_core/kit_core.dart';

import 'models/outbox_entry.dart';
import 'stores/outbox_store.dart';

/// Records local writes so they can be synced later.
///
/// This is the one switch between an offline app and a hybrid app: the
/// repository code is identical, only the injected recorder differs.
abstract interface class ChangeRecorder {
  /// Does nothing — for offline apps.
  const factory none() = _NoopChangeRecorder;

  Future<void> record({
    required String entityType,
    required String entityId,
    required SyncOperation operation,
    Map<String, Object?> payload,
  });
}

class _NoopChangeRecorder implements ChangeRecorder {
  const new();

  @override
  Future<void> record({
    required String entityType,
    required String entityId,
    required SyncOperation operation,
    Map<String, Object?> payload = const {},
  }) async {}
}

/// Writes every change to the [OutboxStore] — for hybrid apps.
class OutboxChangeRecorder implements ChangeRecorder {
  const new({required this._outbox, required this._ids, required this._clock});

  final OutboxStore _outbox;
  final IdGenerator _ids;
  final Clock _clock;

  @override
  Future<void> record({
    required String entityType,
    required String entityId,
    required SyncOperation operation,
    Map<String, Object?> payload = const {},
  }) => _outbox.enqueue(
    OutboxEntry(
      id: _ids.newId(),
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: payload,
      createdAt: _clock.nowUtc(),
    ),
  );
}

/// Something that can be asked to sync soon (the `SyncEngine`).
/// Repositories depend on this tiny interface, not on the engine itself.
abstract interface class SyncRequester {
  void requestSync();
}
