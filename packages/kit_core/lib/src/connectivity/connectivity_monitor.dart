import 'dart:async';

/// Whether the device has a network connection.
///
/// This is a *hint*, not proof of internet access: a café Wi-Fi with a login
/// page reports "online". Use it to show a banner and to trigger a sync
/// attempt — never to block a request. The request itself is the real test.
abstract interface class ConnectivityMonitor {
  /// Current value first, then every change (distinct).
  Stream<bool> watchOnline();

  Future<bool> isOnline();
}

/// Always online. For offline-mode apps (nothing to monitor) and tests.
class AlwaysOnline implements ConnectivityMonitor {
  const new();

  @override
  Stream<bool> watchOnline() => Stream.value(true);

  @override
  Future<bool> isOnline() async => true;
}

/// Controllable monitor for tests: `monitor.online = false`.
class FakeConnectivityMonitor implements ConnectivityMonitor {
  new({this._online = true});

  bool _online;
  final _changes = StreamController<bool>.broadcast();

  bool get online => _online;
  set online(bool value) {
    if (value == _online) return;
    _online = value;
    _changes.add(value);
  }

  @override
  Stream<bool> watchOnline() async* {
    yield _online;
    yield* _changes.stream;
  }

  @override
  Future<bool> isOnline() async => _online;
}
