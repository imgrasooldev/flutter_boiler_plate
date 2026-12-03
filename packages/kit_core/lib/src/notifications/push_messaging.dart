/// Server-sent push (FCM, APNs, OneSignal…). Only meaningful when the app
/// has a server (online / hybrid).
///
/// The kit ships no push provider on purpose: each one needs its own
/// platform setup files. Implement this interface in your app (see
/// `docs/notifications.md`) and register it instead of [NoPushMessaging].
abstract interface class PushMessaging {
  /// The device token to send to your server, or `null` when unavailable.
  Future<String?> token();

  /// Fires when the token changes; send the new one to the server.
  Stream<String> get tokenRefreshes;

  /// Data of messages received while the app is open.
  Stream<Map<String, Object?>> get messages;
}

/// No push. The default, and the right answer for offline apps.
class NoPushMessaging implements PushMessaging {
  const new();

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Stream<Map<String, Object?>> get messages => const Stream.empty();
}
