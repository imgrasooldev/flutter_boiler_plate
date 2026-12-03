import 'dart:async';

/// Tells whoever owns the session that the server rejected the token (HTTP
/// 401). The network layer calls [notify]; the auth feature listens and signs
/// the user out. Neither side imports the other.
class SessionExpiry {
  final _expired = StreamController<void>.broadcast(sync: true);

  Stream<void> get stream => _expired.stream;

  void notify() => _expired.add(null);

  Future<void> dispose() => _expired.close();
}
