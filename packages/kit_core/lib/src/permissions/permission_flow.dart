/// What the platform says about one permission.
enum PermissionStatus {
  granted,

  /// Not yet asked, or refused once — asking again shows the system dialog.
  denied,

  /// Refused for good (or blocked by parental controls): the system dialog
  /// will not appear again; only the Settings app can change it.
  permanentlyDenied,
}

/// One permission (camera, location, notifications…) behind an interface,
/// so screens never import a plugin. Write an adapter per permission — for
/// example over `permission_handler` (see docs/permissions.md).
abstract interface class PermissionAccess {
  Future<PermissionStatus> status();

  /// Shows the system dialog (when the platform still allows it).
  Future<PermissionStatus> request();

  /// Opens this app's page in system settings. `false` if not possible.
  Future<bool> openSettings();
}

/// The store-friendly way to ask:
///
/// 1. Already allowed → done, no dialog.
/// 2. Explain first, in the app's words, *why* — only then the system
///    dialog (Apple and Google both recommend this; users say yes more).
/// 3. Refused for good → offer to open Settings instead of asking in vain.
///
/// [explain] and [offerSettings] show the app's own dialogs and return
/// whether the user agreed. Returns whether the permission is granted.
Future<bool> ensurePermission(
  PermissionAccess access, {
  required Future<bool> Function() explain,
  required Future<bool> Function() offerSettings,
}) async {
  var status = await access.status();
  if (status == PermissionStatus.granted) return true;

  if (status == PermissionStatus.denied) {
    if (!await explain()) return false;
    status = await access.request();
    if (status == PermissionStatus.granted) return true;
  }

  if (status == PermissionStatus.permanentlyDenied && await offerSettings()) {
    await access.openSettings();
  }
  // Whatever happens in Settings, the next ensurePermission call sees it.
  return false;
}
