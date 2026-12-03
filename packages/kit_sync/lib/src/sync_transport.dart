import 'package:kit_core/kit_core.dart';

import 'models/outbox_entry.dart';
import 'models/transport_models.dart';

/// How the engine talks to the server. `kit_network` ships an HTTP version
/// that follows `docs/sync-protocol.md`; a Firebase or Supabase version
/// would implement this same interface.
abstract interface class SyncTransport {
  /// Sends local changes. Must be idempotent on [OutboxEntry.id].
  Future<Result<PushResponse>> push(List<OutboxEntry> entries);

  /// Fetches server changes for [entityType] after [cursor].
  Future<Result<PullPage>> pull({
    required String entityType,
    String? cursor,
    int limit = 200,
  });
}
