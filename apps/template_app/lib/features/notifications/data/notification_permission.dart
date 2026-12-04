import 'package:kit_core/kit_core.dart';

/// Notification permission as a [PermissionAccess], over the [Notifier].
///
/// The platforms do not say whether a refusal is final, so a refused
/// request counts as "only Settings can change it" — the right advice on
/// Android 13+ (asks at most twice) and iOS (asks once).
class NotificationPermission implements PermissionAccess {
  const new(this._notifier, {this._openSettings});

  final Notifier _notifier;
  final Future<bool> Function()? _openSettings;

  @override
  Future<PermissionStatus> status() async => await _notifier.hasPermission()
      ? PermissionStatus.granted
      : PermissionStatus.denied;

  @override
  Future<PermissionStatus> request() async =>
      await _notifier.requestPermission()
      ? PermissionStatus.granted
      : PermissionStatus.permanentlyDenied;

  @override
  Future<bool> openSettings() async => await _openSettings?.call() ?? false;
}
