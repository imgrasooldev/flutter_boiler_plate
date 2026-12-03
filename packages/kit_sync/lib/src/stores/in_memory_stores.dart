import 'dart:async';

import '../models/outbox_entry.dart';
import 'outbox_store.dart';

/// Non-persistent [OutboxStore]. For tests and prototypes only — changes are
/// lost when the app closes.
class InMemoryOutboxStore implements OutboxStore {
  final _entries = <String, OutboxEntry>{};
  final _count = StreamController<int>.broadcast();

  List<OutboxEntry> get entries => List.unmodifiable(_entries.values);

  @override
  Future<void> enqueue(OutboxEntry entry) async {
    _entries[entry.id] = entry;
    _emit();
  }

  @override
  Future<List<OutboxEntry>> due({
    required DateTime now,
    int limit = 100,
  }) async {
    final ready = _entries.values.where((e) => e.isDue(now)).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return ready.take(limit).toList();
  }

  @override
  Future<bool> hasPending(String entityType, String entityId) async => _entries
      .values
      .any((e) => e.entityType == entityType && e.entityId == entityId);

  @override
  Future<void> remove(Iterable<String> ids) async {
    ids.forEach(_entries.remove);
    _emit();
  }

  @override
  Future<void> markFailed(
    String id, {
    required String error,
    required DateTime retryAt,
  }) async {
    final entry = _entries[id];
    if (entry != null) {
      _entries[id] = entry.failed(error: error, retryAt: retryAt);
    }
  }

  @override
  Stream<int> watchPendingCount() async* {
    yield _entries.length;
    yield* _count.stream;
  }

  void _emit() => _count.add(_entries.length);
}

/// Non-persistent [SyncCursorStore], for tests.
class InMemoryCursorStore implements SyncCursorStore {
  final cursors = <String, String>{};

  @override
  Future<String?> read(String entityType) async => cursors[entityType];

  @override
  Future<void> write(String entityType, String cursor) async =>
      cursors[entityType] = cursor;
}
