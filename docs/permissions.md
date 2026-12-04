# Permissions

Screens never import a permission plugin. Each permission is a small
`PermissionAccess` adapter, and every request goes through one flow:

```dart
final ok = await askPermission(
  context,
  NotificationPermission(notifier),
  title: l10n.notificationsAllow,
  reason: l10n.notificationsWhy,   // *why* the app needs it, in plain words
);
```

1. Already allowed → returns `true`, no dialog.
2. Otherwise the app's own dialog explains why → **Continue** → system dialog.
3. Refused for good → offers **Open settings** instead of asking in vain.

The logic (`ensurePermission`, kit_core) is unit-tested; the dialogs
(`askPermission`, `lib/app/permissions/`) use the app's translations.

## Adding camera, location, photos…

The kit does not depend on a permission plugin (each one adds native
configuration and store questions). When an app needs one, add
[`permission_handler`](https://pub.dev/packages/permission_handler) and one
adapter:

```dart
import 'package:kit_core/kit_core.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

class PluginPermission implements PermissionAccess {
  const PluginPermission(this._permission);

  final ph.Permission _permission;

  @override
  Future<PermissionStatus> status() async => _map(await _permission.status);

  @override
  Future<PermissionStatus> request() async => _map(await _permission.request());

  @override
  Future<bool> openSettings() => ph.openAppSettings();

  static PermissionStatus _map(ph.PermissionStatus s) => s.isGranted || s.isLimited
      ? PermissionStatus.granted
      : s.isPermanentlyDenied || s.isRestricted
          ? PermissionStatus.permanentlyDenied
          : PermissionStatus.denied;
}

// askPermission(context, const PluginPermission(ph.Permission.camera), …)
```

Then, per platform:

- **Android:** `<uses-permission android:name="android.permission.CAMERA" />`
  in `AndroidManifest.xml`.
- **iOS:** the usage text in `ios/Runner/Info.plist`
  (`NSCameraUsageDescription`) — the App Store rejects vague texts like
  "needs camera"; say what for. Enable only the permissions you use, as the
  plugin's README describes, so unused APIs are not compiled in.
- Update the [privacy manifest](store-compliance.md#privacy-manifest-ios) if
  the permission collects data.
