// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Kit';

  @override
  String get navNotes => 'Notes';

  @override
  String get navSettings => 'Settings';

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesSearchHint => 'Search notes';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptyMessage =>
      'Your notes stay on this device and work without internet.';

  @override
  String get notesNoResults => 'Nothing matches your search';

  @override
  String get noteNew => 'New note';

  @override
  String get noteEdit => 'Edit note';

  @override
  String get noteUntitled => 'Untitled';

  @override
  String get noteTitleLabel => 'Title';

  @override
  String get noteBodyLabel => 'Write something…';

  @override
  String get noteSaved => 'Note saved';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get noteDeleteTitle => 'Delete this note?';

  @override
  String get noteDeleteMessage => 'This cannot be undone.';

  @override
  String get noteTitleRequired => 'Please give the note a title';

  @override
  String noteTitleTooLong(int max) {
    return 'Keep the title under $max characters';
  }

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionRefresh => 'Refresh';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorOffline => 'You are offline. Check your connection.';

  @override
  String get errorTimeout =>
      'The server is taking too long. Try again shortly.';

  @override
  String get errorServer => 'The server had a problem. Try again shortly.';

  @override
  String get errorSession => 'Your session has expired. Please sign in again.';

  @override
  String get errorNotFound => 'This item no longer exists.';

  @override
  String get errorConflict =>
      'This was changed on another device. Refresh and try again.';

  @override
  String get errorStorage => 'Could not save on this device. Is storage full?';

  @override
  String get errorValidation => 'Please check the highlighted fields.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get settingsData => 'Data';

  @override
  String get dataModeOffline => 'Offline — data stays on this device';

  @override
  String get dataModeOnline => 'Online — data lives on the server';

  @override
  String get dataModeHybrid => 'Hybrid — works offline, syncs when online';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncNever => 'Not synced yet';

  @override
  String get syncInProgress => 'Syncing…';

  @override
  String syncLastAt(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat(
      'yMMMd Hm',
      localeName,
    );
    final String timeString = timeDateFormat.format(time);

    return 'Last synced $timeString';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting',
      one: '1 change waiting',
      zero: 'All changes synced',
    );
    return '$_temp0';
  }

  @override
  String get offlineBannerOnline =>
      'You\'re offline. Some actions need a connection.';

  @override
  String get offlineBannerHybrid =>
      'You\'re offline. Changes are saved and will sync later.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginEmailInvalid => 'Enter a valid email address';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginPasswordRequired => 'Enter your password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginWrongCredentials => 'Email or password is incorrect.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutMessage => 'You will need to sign in again to use the app.';

  @override
  String get onboarding1Title => 'Fast and simple';

  @override
  String get onboarding1Body => 'Everything you need, one tap away.';

  @override
  String get onboarding2Title => 'Works without internet';

  @override
  String get onboarding2Body =>
      'Keep working offline. Your data is saved on the device.';

  @override
  String get onboarding3Title => 'Yours and private';

  @override
  String get onboarding3Body => 'Your data stays safe and under your control.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get backupExport => 'Back up to a file';

  @override
  String get backupExportHint =>
      'Save all your data and keep the file somewhere safe.';

  @override
  String get backupRestore => 'Restore from a file';

  @override
  String get backupRestoreHint =>
      'Replace the data on this device with a backup.';

  @override
  String get backupRestoreTitle => 'Replace all data?';

  @override
  String get backupRestoreMessage =>
      'Everything on this device will be replaced by the backup. This cannot be undone.';

  @override
  String backupRestored(int rows) {
    return 'Restored $rows records';
  }

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredMessage =>
      'This version is no longer supported. Please update to continue.';

  @override
  String get updateNow => 'Update';

  @override
  String get updateAvailable => 'A new version is available';

  @override
  String get updateLater => 'Later';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get appLockSwitch => 'Lock with fingerprint or face';

  @override
  String get appLockHint =>
      'Ask to unlock when the app opens or returns after 30 seconds.';

  @override
  String get appLockUnavailable =>
      'This device has no fingerprint, face or PIN lock.';

  @override
  String get appLockTitle => 'App locked';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockReason => 'Unlock to continue';

  @override
  String get notificationsAllow => 'Allow notifications';

  @override
  String get notificationsAllowed => 'Notifications are on';

  @override
  String get notificationsDenied =>
      'Notifications are off. You can turn them on in system settings.';

  @override
  String get notificationsTest => 'Send a test reminder';

  @override
  String get notificationsTestHint =>
      'Arrives in 5 seconds, even if you close the app.';

  @override
  String get notificationsTestScheduled =>
      'Reminder set for 5 seconds from now';

  @override
  String get notificationsTestTitle => 'It works!';

  @override
  String get notificationsTestBody => 'Tap to open Settings.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountMessage =>
      'Your account and its data will be removed from the server and this device. This cannot be undone.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsAbout => 'About';

  @override
  String get privacyAnalytics => 'Share usage statistics';

  @override
  String get privacyAnalyticsHint =>
      'Anonymous screens and actions, to improve the app.';

  @override
  String get privacyCrashReports => 'Send crash reports';

  @override
  String get privacyCrashReportsHint =>
      'Technical details when something breaks. No personal data.';

  @override
  String get aboutPrivacyPolicy => 'Privacy policy';

  @override
  String get aboutTerms => 'Terms of use';

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String get aboutVersion => 'Version';

  @override
  String get reviewSection => 'Feedback';

  @override
  String get reviewRateApp => 'Rate this app';

  @override
  String get reviewRateAppHint => 'A review helps others find the app';

  @override
  String get notificationsWhy =>
      'We use notifications only for reminders you set yourself. You can turn them off any time.';

  @override
  String get permissionContinue => 'Continue';

  @override
  String get permissionNotNow => 'Not now';

  @override
  String get permissionBlocked =>
      'This permission is turned off. You can allow it in the system settings for this app.';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get debugMenu => 'Developer menu';

  @override
  String get debugMenuHint =>
      'Server, network log, sync and test tools. Not in production builds.';

  @override
  String get debugBuild => 'Build';

  @override
  String get debugEnvironment => 'Environment';

  @override
  String get debugDataMode => 'Data mode';

  @override
  String get debugServer => 'Server';

  @override
  String get debugBaseUrl => 'API base URL';

  @override
  String get debugBaseUrlHint => 'Empty = the env file\'s value';

  @override
  String get debugMockServer => 'Mock server';

  @override
  String get debugMockServerHint =>
      'Answer every request from memory, no backend needed';

  @override
  String get debugSave => 'Save';

  @override
  String get debugReset => 'Reset';

  @override
  String get debugRestartToApply => 'Saved. Restart the app to apply.';

  @override
  String get debugSlowNetwork => 'Slow network (2 s)';

  @override
  String get debugFlakyNetwork => 'Flaky network (30% fail)';

  @override
  String get debugClearMockData => 'Clear mock server data';

  @override
  String get debugCleared => 'Cleared';

  @override
  String get debugNetworkLog => 'Network log';

  @override
  String debugRequestCount(int count) {
    return '$count requests';
  }

  @override
  String get debugNoRequests => 'No requests yet';

  @override
  String get debugClear => 'Clear';

  @override
  String get debugSync => 'Sync';

  @override
  String get debugPending => 'Waiting to sync';

  @override
  String get debugLastSynced => 'Last synced';

  @override
  String get debugNever => 'Never';

  @override
  String get debugSyncNow => 'Sync now';

  @override
  String get debugFlags => 'Remote config';

  @override
  String get debugNoFlags => 'No flags';

  @override
  String get debugRefresh => 'Refresh';

  @override
  String get debugTools => 'Tools';

  @override
  String get debugTestNotification => 'Show a test notification';

  @override
  String get debugTestCrash => 'Send a test crash report';

  @override
  String get debugTestCrashSent =>
      'Test crash report sent (if crash reports are on)';
}
