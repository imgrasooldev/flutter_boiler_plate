import 'package:kit_app/kit_app.dart';

import '../features/about/about_module.dart';
import '../features/app_lock/app_lock_module.dart';
import '../features/auth/auth_module.dart';
import '../features/backup/backup_module.dart';
import '../features/debug/debug_module.dart';
import '../features/notes/notes_module.dart';
import '../features/notifications/notifications_module.dart';
import '../features/onboarding/onboarding_module.dart';
import '../features/review/review_module.dart';
import '../features/settings/settings_module.dart';

/// The whole app, feature by feature.
///
/// * Order = route-guard order (onboarding before sign-in) and
///   bottom-navigation order (notes, then settings).
/// * Each module decides for itself which data modes it runs in: `AuthModule`
///   only with a server, `BackupModule` only without one; app lock and
///   notifications everywhere. Keep them all
///   listed — the right ones switch on per build.
///
/// Add a feature: generate it (`mason make feature`), then add one line here.
/// Remove a feature: delete its line and folder.
const List<FeatureModule> appModules = [
  OnboardingModule(),
  AuthModule(),
  NotesModule(),
  SettingsModule(),
  BackupModule(),
  AppLockModule(),
  NotificationsModule(),
  ReviewModule(),
  AboutModule(),
  // Developer menu: development and staging builds only, so production
  // builds do not even contain its code.
  if (!_isProduction) DebugModule(),
];

const _isProduction = String.fromEnvironment('APP_ENV') == 'production';
