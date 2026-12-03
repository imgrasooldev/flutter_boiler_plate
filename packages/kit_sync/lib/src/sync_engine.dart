import 'dart:async';

import 'package:kit_core/kit_core.dart';

import 'change_recorder.dart';
import 'models/sync_status.dart';
import 'retry_policy.dart';
import 'stores/outbox_store.dart';
import 'sync_adapter.dart';
import 'sync_transport.dart';

/// Runs a sync cycle: push the outbox, then pull every entity type.
///
/// * Safe to call from anywhere, any number of times — concurrent calls
///   share one running cycle.
/// * Push before pull, so the server already has our edits when we pull and
///   conflict policies see the freshest state.
/// * A cursor is saved only after its page is applied: a crash re-pulls the
///   page instead of skipping it.
class SyncEngine implements SyncRequester {
  new({
    required this._outbox,
    required this._cursors,
    required this._transport,
    required List<SyncAdapter> adapters,
    this._clock = const SystemClock(),
    RetryPolicy? retryPolicy,
    this._logger = const SilentLogger(),
    this.pushBatchSize = 100,
    this.pullPageSize = 200,
  }) : _adapters = List.unmodifiable(adapters),
       _retry = retryPolicy ?? RetryPolicy() {
    _pendingSubscription = _outbox.watchPendingCount().listen(
      (count) => _setStatus(_status.copyWith(pendingCount: count)),
    );
  }

  final OutboxStore _outbox;
  final SyncCursorStore _cursors;
  final SyncTransport _transport;
  final List<SyncAdapter> _adapters;
  final Clock _clock;
  final RetryPolicy _retry;
  final AppLogger _logger;
  final int pushBatchSize;
  final int pullPageSize;

  final _statusController = StreamController<SyncStatus>.broadcast();
  late final StreamSubscription<int> _pendingSubscription;
  SyncStatus _status = const SyncStatus();
  Future<Result<void>>? _running;
  Timer? _autoSyncTimer;
  StreamSubscription<bool>? _reconnectSubscription;

  SyncStatus get status => _status;

  /// Current status first, then every change.
  Stream<SyncStatus> watchStatus() async* {
    yield _status;
    yield* _statusController.stream;
  }

  /// Runs one full cycle, or joins the one already running.
  Future<Result<void>> sync() =>
      _running ??= _runCycle().whenComplete(() => _running = null);

  /// Fire-and-forget version, for repositories after a local write.
  @override
  void requestSync() => unawaited(sync());

  /// Syncs every [interval] while the app runs. Mobile OSes may pause this in
  /// the background — it is a convenience, not a guarantee.
  void startAutoSync(Duration interval) {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer.periodic(interval, (_) => requestSync());
  }

  /// Syncs every time [online] flips from `false` to `true`, so edits made
  /// without a connection reach the server as soon as it is back.
  ///
  /// ```dart
  /// engine.syncOnReconnect(connectivity.watchOnline());
  /// ```
  void syncOnReconnect(Stream<bool> online) {
    unawaited(_reconnectSubscription?.cancel());
    var wasOnline = true;
    _reconnectSubscription = online.listen((isOnline) {
      if (isOnline && !wasOnline) requestSync();
      wasOnline = isOnline;
    });
  }

  Future<void> dispose() async {
    _autoSyncTimer?.cancel();
    await _reconnectSubscription?.cancel();
    await _pendingSubscription.cancel();
    await _statusController.close();
  }

  Future<Result<void>> _runCycle() async {
    _setStatus(_status.copyWith(phase: SyncPhase.syncing, clearFailure: true));
    _logger.debug('sync: started');

    final result = await (await _push()).andThen((_) => _pullAll());

    switch (result) {
      case Ok():
        _setStatus(
          _status.copyWith(
            phase: SyncPhase.idle,
            lastSyncedAt: _clock.nowUtc(),
          ),
        );
        _logger.info('sync: finished');
      case Err(:final failure):
        _setStatus(
          _status.copyWith(phase: SyncPhase.failed, lastFailure: failure),
        );
        _logger.warning('sync: failed', error: failure);
    }
    return result;
  }

  Future<Result<void>> _push() async {
    while (true) {
      final batch = await _outbox.due(
        now: _clock.nowUtc(),
        limit: pushBatchSize,
      );
      if (batch.isEmpty) return ok;

      final response = await _transport.push(batch);
      switch (response) {
        case Err(:final failure):
          // Whole batch failed (offline, 5xx): schedule a retry for each entry.
          for (final entry in batch) {
            await _outbox.markFailed(
              entry.id,
              error: failure.toString(),
              retryAt: _clock.nowUtc().add(_retry.delayFor(entry.attempts + 1)),
            );
          }
          return Result.err(failure);
        case Ok(value: final pushed):
          await _outbox.remove(pushed.accepted);
          // Permanently rejected changes are dropped and logged; retrying a
          // validation error would only fail forever.
          await _outbox.remove(pushed.rejected.keys);
          pushed.rejected.forEach(
            (id, reason) => _logger.warning('sync: rejected $id — $reason'),
          );
          // Entries the server did not mention are retried later, never in
          // this loop — that would spin forever.
          for (final entry in batch) {
            if (pushed.accepted.contains(entry.id) ||
                pushed.rejected.containsKey(entry.id)) {
              continue;
            }
            await _outbox.markFailed(
              entry.id,
              error: 'not acknowledged by server',
              retryAt: _clock.nowUtc().add(_retry.delayFor(entry.attempts + 1)),
            );
          }
          if (batch.length < pushBatchSize) return ok;
      }
    }
  }

  Future<Result<void>> _pullAll() async {
    for (final adapter in _adapters) {
      final result = await _pull(adapter);
      if (result.isErr) return result;
    }
    return ok;
  }

  Future<Result<void>> _pull(SyncAdapter adapter) async {
    var cursor = await _cursors.read(adapter.entityType);
    while (true) {
      final page = await _transport.pull(
        entityType: adapter.entityType,
        cursor: cursor,
        limit: pullPageSize,
      );
      switch (page) {
        case Err(:final failure):
          return Result.err(failure);
        case Ok(value: final page):
          if (page.changes.isNotEmpty) {
            final applied = await guard(
              () => adapter.applyRemoteChanges(page.changes),
              onError: (e, s) => StorageFailure(cause: e, stackTrace: s),
            );
            if (applied case Err(:final failure)) return Result.err(failure);
          }
          if (page.nextCursor != null) {
            cursor = page.nextCursor;
            await _cursors.write(adapter.entityType, cursor!);
          }
          if (!page.hasMore) return ok;
      }
    }
  }

  void _setStatus(SyncStatus next) {
    if (next == _status) return;
    _status = next;
    if (!_statusController.isClosed) _statusController.add(next);
  }
}
