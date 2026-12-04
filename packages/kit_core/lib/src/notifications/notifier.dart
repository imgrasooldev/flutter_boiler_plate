import 'dart:async';

/// Notifications shown by the device itself — reminders, "export finished".
/// Works with no server, so it is available in every data mode.
///
/// The Flutter implementation is `LocalNotifier` in `kit_app`.
abstract interface class Notifier {
  /// Whether notifications may be shown right now, without asking.
  Future<bool> hasPermission();

  /// Asks the user once (Android 13+, iOS). `false` if they said no.
  Future<bool> requestPermission();

  Future<void> show({
    required int id,
    required String title,
    String? body,
    String? payload,
  });

  /// Shows at [at] (any time zone; converted to an absolute instant), even
  /// if the app is closed.
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    String? body,
    String? payload,
  });

  Future<void> cancel(int id);

  /// The payload of every notification the user taps.
  Stream<String?> get taps;
}

/// Does nothing. For platforms without notifications, and previews.
class NoopNotifier implements Notifier {
  const new();

  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> show({
    required int id,
    required String title,
    String? body,
    String? payload,
  }) async {}

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    String? body,
    String? payload,
  }) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Stream<String?> get taps => const Stream.empty();
}

/// Remembers what would have been shown. For tests.
class FakeNotifier implements Notifier {
  final shown = <int, String>{};
  final scheduled = <int, DateTime>{};
  final _taps = StreamController<String?>.broadcast();
  bool permission = true;

  void tap(String? payload) => _taps.add(payload);

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<bool> requestPermission() async => permission;

  @override
  Future<void> show({
    required int id,
    required String title,
    String? body,
    String? payload,
  }) async => shown[id] = title;

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    String? body,
    String? payload,
  }) async => scheduled[id] = at;

  @override
  Future<void> cancel(int id) async {
    shown.remove(id);
    scheduled.remove(id);
  }

  @override
  Stream<String?> get taps => _taps.stream;
}
