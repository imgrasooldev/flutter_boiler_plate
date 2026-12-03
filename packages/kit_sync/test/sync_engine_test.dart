import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:test/test.dart';

/// Scripted server: returns whatever the test queues up.
class FakeTransport implements SyncTransport {
  final pushed = <List<OutboxEntry>>[];
  Result<PushResponse>? pushResult;
  final pullPages = <Result<PullPage>>[];

  @override
  Future<Result<PushResponse>> push(List<OutboxEntry> entries) async {
    pushed.add(entries);
    return pushResult ??
        Result.ok(PushResponse(accepted: entries.map((e) => e.id).toSet()));
  }

  @override
  Future<Result<PullPage>> pull({
    required String entityType,
    String? cursor,
    int limit = 200,
  }) async => pullPages.isEmpty
      ? const Result.ok(PullPage(changes: []))
      : pullPages.removeAt(0);
}

class RecordingAdapter implements SyncAdapter {
  final applied = <RemoteChange>[];

  @override
  String get entityType => 'notes';

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) async =>
      applied.addAll(changes);
}

RemoteChange change(String id) => RemoteChange(
  entityId: id,
  operation: SyncOperation.upsert,
  payload: {'id': id},
  meta: RecordMeta(updatedAt: DateTime.utc(2026)),
);

void main() {
  late InMemoryOutboxStore outbox;
  late InMemoryCursorStore cursors;
  late FakeTransport transport;
  late RecordingAdapter adapter;
  late FixedClock clock;
  late SyncEngine engine;
  late OutboxChangeRecorder recorder;

  setUp(() {
    outbox = InMemoryOutboxStore();
    cursors = InMemoryCursorStore();
    transport = FakeTransport();
    adapter = RecordingAdapter();
    clock = FixedClock(DateTime.utc(2026));
    engine = SyncEngine(
      outbox: outbox,
      cursors: cursors,
      transport: transport,
      adapters: [adapter],
      clock: clock,
    );
    recorder = OutboxChangeRecorder(
      outbox: outbox,
      ids: SequentialIdGenerator(),
      clock: clock,
    );
  });

  tearDown(() => engine.dispose());

  Future<void> recordNote(String id) => recorder.record(
    entityType: 'notes',
    entityId: id,
    operation: SyncOperation.upsert,
    payload: {'id': id},
  );

  test('pushes the outbox and clears accepted entries', () async {
    await recordNote('n1');
    await recordNote('n2');

    final result = await engine.sync();

    expect(result.isOk, isTrue);
    expect(transport.pushed.single, hasLength(2));
    expect(outbox.entries, isEmpty);
    expect(engine.status.lastSyncedAt, clock.nowUtc());
  });

  test('keeps entries and schedules a retry when the server is down', () async {
    await recordNote('n1');
    transport.pushResult = const Result.err(
      NetworkFailure(NetworkFailureKind.offline),
    );

    final result = await engine.sync();

    expect(result.failureOrNull, isA<NetworkFailure>());
    expect(engine.status.phase, SyncPhase.failed);
    final entry = outbox.entries.single;
    expect(entry.attempts, 1);
    expect(entry.nextAttemptAt!.isAfter(clock.nowUtc()), isTrue);
    // Not due yet, so an immediate retry pushes nothing.
    expect(await outbox.due(now: clock.nowUtc()), isEmpty);
  });

  test('pulls every page and stores the cursor after applying it', () async {
    transport.pullPages.addAll([
      Result.ok(
        PullPage(changes: [change('a')], nextCursor: 'c1', hasMore: true),
      ),
      Result.ok(PullPage(changes: [change('b')], nextCursor: 'c2')),
    ]);

    await engine.sync();

    expect(adapter.applied.map((c) => c.entityId), ['a', 'b']);
    expect(cursors.cursors['notes'], 'c2');
  });

  test('concurrent sync calls share one cycle', () async {
    await recordNote('n1');

    await Future.wait([engine.sync(), engine.sync(), engine.sync()]);

    expect(transport.pushed, hasLength(1));
  });

  group('ConflictPolicy', () {
    final older = RecordMeta(updatedAt: DateTime.utc(2026));
    final newer = RecordMeta(updatedAt: DateTime.utc(2027));

    test('ClientWinsWhilePending protects unsynced edits', () {
      const policy = ClientWinsWhilePending();
      expect(
        policy.shouldApplyRemote(
          local: older,
          remote: newer,
          localHasPendingChanges: true,
        ),
        isFalse,
      );
      expect(
        policy.shouldApplyRemote(
          local: older,
          remote: newer,
          localHasPendingChanges: false,
        ),
        isTrue,
      );
    });

    test('LastWriteWins compares timestamps', () {
      const policy = LastWriteWins();
      expect(
        policy.shouldApplyRemote(
          local: newer,
          remote: older,
          localHasPendingChanges: false,
        ),
        isFalse,
      );
    });
  });

  test('RetryPolicy grows exponentially and respects the cap', () {
    final policy = RetryPolicy(
      baseDelay: const Duration(seconds: 1),
      maxDelay: const Duration(seconds: 10),
    );
    expect(policy.delayFor(1).inMilliseconds, inInclusiveRange(800, 1200));
    expect(policy.delayFor(3).inMilliseconds, inInclusiveRange(3200, 4800));
    expect(policy.delayFor(30).inMilliseconds, lessThanOrEqualTo(12000));
  });

  test('syncs again when the connection comes back', () async {
    final monitor = FakeConnectivityMonitor(online: false);
    engine.syncOnReconnect(monitor.watchOnline());
    await recordNote('n1');
    await pumpEventQueue();
    expect(transport.pushed, isEmpty, reason: 'still offline');

    monitor.online = true;
    await pumpEventQueue();

    expect(transport.pushed, hasLength(1));
  });
}
