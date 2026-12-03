# Notifications

## Local (every mode)

Already wired. `di<Notifier>()` shows or schedules notifications on the
device — no server, no account. A payload that is a route (`/notes/42`)
opens that page when tapped. Settings → Notifications asks for permission
and can send a test reminder.

Android needs nothing more (permissions, boot receiver and desugaring are
set up). iOS asks the user on the first `requestPermission()`.

## Push (online / hybrid)

The kit has no push SDK built in: Firebase, OneSignal and others each need
their own config files, and offline apps need none. Add one in four steps:

1. Follow the provider's Flutter setup (for FCM: `flutterfire configure`,
   then add `firebase_core` and `firebase_messaging` to the app).
2. Implement `PushMessaging`:

   ```dart
   class FcmPushMessaging implements PushMessaging {
     @override
     Future<String?> token() => FirebaseMessaging.instance.getToken();

     @override
     Stream<String> get tokenRefreshes => FirebaseMessaging.instance.onTokenRefresh;

     @override
     Stream<Map<String, Object?>> get messages =>
         FirebaseMessaging.onMessage.map((m) => m.data);
   }
   ```

3. Register it in `injector.dart` instead of `NoPushMessaging`.
4. After sign-in, send `token()` (and every `tokenRefreshes` value) to your
   server, e.g. `POST /v1/devices {token, platform}`. To show a message that
   arrives while the app is open, pass it to `di<Notifier>().show(...)`.
