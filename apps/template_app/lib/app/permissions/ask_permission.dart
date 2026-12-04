import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// [ensurePermission] with the app's own dialogs: first *why* ([reason]),
/// then the system dialog; if it was refused for good, an offer to open
/// Settings.
///
/// ```dart
/// if (await askPermission(context, CameraPermission(), title: l10n.scanTitle,
///     reason: l10n.scanWhyCamera)) { … }
/// ```
Future<bool> askPermission(
  BuildContext context,
  PermissionAccess access, {
  required String title,
  required String reason,
}) {
  final l10n = context.l10n;
  return ensurePermission(
    access,
    explain: () async =>
        context.mounted &&
        await confirm(
          context,
          title: title,
          message: reason,
          confirmLabel: l10n.permissionContinue,
          cancelLabel: l10n.permissionNotNow,
        ),
    offerSettings: () async =>
        context.mounted &&
        await confirm(
          context,
          title: title,
          message: l10n.permissionBlocked,
          confirmLabel: l10n.permissionOpenSettings,
          cancelLabel: l10n.permissionNotNow,
        ),
  );
}
