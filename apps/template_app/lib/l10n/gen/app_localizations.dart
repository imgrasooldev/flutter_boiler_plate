import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Flutter Kit'**
  String get appTitle;

  /// No description provided for @navNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get navNotes;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @notesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get notesSearchHint;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your notes stay on this device and work without internet.'**
  String get notesEmptyMessage;

  /// No description provided for @notesNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search'**
  String get notesNoResults;

  /// No description provided for @noteNew.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get noteNew;

  /// No description provided for @noteEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get noteEdit;

  /// No description provided for @noteUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get noteUntitled;

  /// No description provided for @noteTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get noteTitleLabel;

  /// No description provided for @noteBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Write something…'**
  String get noteBodyLabel;

  /// No description provided for @noteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get noteSaved;

  /// No description provided for @noteDeleted.
  ///
  /// In en, this message translates to:
  /// **'Note deleted'**
  String get noteDeleted;

  /// No description provided for @noteDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get noteDeleteTitle;

  /// No description provided for @noteDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get noteDeleteMessage;

  /// No description provided for @noteTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please give the note a title'**
  String get noteTitleRequired;

  /// No description provided for @noteTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the title under {max} characters'**
  String noteTitleTooLong(int max);

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get actionRefresh;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Check your connection.'**
  String get errorOffline;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long. Try again shortly.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again shortly.'**
  String get errorServer;

  /// No description provided for @errorSession.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorSession;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This was changed on another device. Refresh and try again.'**
  String get errorConflict;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not save on this device. Is storage full?'**
  String get errorStorage;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted fields.'**
  String get errorValidation;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @dataModeOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — data stays on this device'**
  String get dataModeOffline;

  /// No description provided for @dataModeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online — data lives on the server'**
  String get dataModeOnline;

  /// No description provided for @dataModeHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid — works offline, syncs when online'**
  String get dataModeHybrid;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNever;

  /// No description provided for @syncInProgress.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncInProgress;

  /// No description provided for @syncLastAt.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncLastAt(DateTime time);

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All changes synced} =1{1 change waiting} other{{count} changes waiting}}'**
  String syncPending(int count);

  /// No description provided for @offlineBannerOnline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Some actions need a connection.'**
  String get offlineBannerOnline;

  /// No description provided for @offlineBannerHybrid.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Changes are saved and will sync later.'**
  String get offlineBannerHybrid;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackup;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmail;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get loginEmailInvalid;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordRequired;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get loginWrongCredentials;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to use the app.'**
  String get signOutMessage;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Fast and simple'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Everything you need, one tap away.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Works without internet'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Keep working offline. Your data is saved on the device.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Yours and private'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Your data stays safe and under your control.'**
  String get onboarding3Body;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Back up to a file'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'Save all your data and keep the file somewhere safe.'**
  String get backupExportHint;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Replace the data on this device with a backup.'**
  String get backupRestoreHint;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Everything on this device will be replaced by the backup. This cannot be undone.'**
  String get backupRestoreMessage;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored {rows} records'**
  String backupRestored(int rows);

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Please update to continue.'**
  String get updateRequiredMessage;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateAvailable;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @appLockSwitch.
  ///
  /// In en, this message translates to:
  /// **'Lock with fingerprint or face'**
  String get appLockSwitch;

  /// No description provided for @appLockHint.
  ///
  /// In en, this message translates to:
  /// **'Ask to unlock when the app opens or returns after 30 seconds.'**
  String get appLockHint;

  /// No description provided for @appLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device has no fingerprint, face or PIN lock.'**
  String get appLockUnavailable;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App locked'**
  String get appLockTitle;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to continue'**
  String get appLockReason;

  /// No description provided for @notificationsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notificationsAllow;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are on'**
  String get notificationsAllowed;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. You can turn them on in system settings.'**
  String get notificationsDenied;

  /// No description provided for @notificationsTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get notificationsTest;

  /// No description provided for @notificationsTestHint.
  ///
  /// In en, this message translates to:
  /// **'Arrives in 5 seconds, even if you close the app.'**
  String get notificationsTestHint;

  /// No description provided for @notificationsTestScheduled.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for 5 seconds from now'**
  String get notificationsTestScheduled;

  /// No description provided for @notificationsTestTitle.
  ///
  /// In en, this message translates to:
  /// **'It works!'**
  String get notificationsTestTitle;

  /// No description provided for @notificationsTestBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open Settings.'**
  String get notificationsTestBody;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account and its data will be removed from the server and this device. This cannot be undone.'**
  String get deleteAccountMessage;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @privacyAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Share usage statistics'**
  String get privacyAnalytics;

  /// No description provided for @privacyAnalyticsHint.
  ///
  /// In en, this message translates to:
  /// **'Anonymous screens and actions, to improve the app.'**
  String get privacyAnalyticsHint;

  /// No description provided for @privacyCrashReports.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get privacyCrashReports;

  /// No description provided for @privacyCrashReportsHint.
  ///
  /// In en, this message translates to:
  /// **'Technical details when something breaks. No personal data.'**
  String get privacyCrashReportsHint;

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacyPolicy;

  /// No description provided for @aboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get aboutTerms;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicenses;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @reviewSection.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get reviewSection;

  /// No description provided for @reviewRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate this app'**
  String get reviewRateApp;

  /// No description provided for @reviewRateAppHint.
  ///
  /// In en, this message translates to:
  /// **'A review helps others find the app'**
  String get reviewRateAppHint;

  /// No description provided for @notificationsWhy.
  ///
  /// In en, this message translates to:
  /// **'We use notifications only for reminders you set yourself. You can turn them off any time.'**
  String get notificationsWhy;

  /// No description provided for @permissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get permissionContinue;

  /// No description provided for @permissionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get permissionNotNow;

  /// No description provided for @permissionBlocked.
  ///
  /// In en, this message translates to:
  /// **'This permission is turned off. You can allow it in the system settings for this app.'**
  String get permissionBlocked;

  /// No description provided for @permissionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionOpenSettings;

  /// No description provided for @debugMenu.
  ///
  /// In en, this message translates to:
  /// **'Developer menu'**
  String get debugMenu;

  /// No description provided for @debugMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Server, network log, sync and test tools. Not in production builds.'**
  String get debugMenuHint;

  /// No description provided for @debugBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get debugBuild;

  /// No description provided for @debugEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get debugEnvironment;

  /// No description provided for @debugDataMode.
  ///
  /// In en, this message translates to:
  /// **'Data mode'**
  String get debugDataMode;

  /// No description provided for @debugServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get debugServer;

  /// No description provided for @debugBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'API base URL'**
  String get debugBaseUrl;

  /// No description provided for @debugBaseUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = the env file\'s value'**
  String get debugBaseUrlHint;

  /// No description provided for @debugMockServer.
  ///
  /// In en, this message translates to:
  /// **'Mock server'**
  String get debugMockServer;

  /// No description provided for @debugMockServerHint.
  ///
  /// In en, this message translates to:
  /// **'Answer every request from memory, no backend needed'**
  String get debugMockServerHint;

  /// No description provided for @debugSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get debugSave;

  /// No description provided for @debugReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get debugReset;

  /// No description provided for @debugRestartToApply.
  ///
  /// In en, this message translates to:
  /// **'Saved. Restart the app to apply.'**
  String get debugRestartToApply;

  /// No description provided for @debugSlowNetwork.
  ///
  /// In en, this message translates to:
  /// **'Slow network (2 s)'**
  String get debugSlowNetwork;

  /// No description provided for @debugFlakyNetwork.
  ///
  /// In en, this message translates to:
  /// **'Flaky network (30% fail)'**
  String get debugFlakyNetwork;

  /// No description provided for @debugClearMockData.
  ///
  /// In en, this message translates to:
  /// **'Clear mock server data'**
  String get debugClearMockData;

  /// No description provided for @debugCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get debugCleared;

  /// No description provided for @debugNetworkLog.
  ///
  /// In en, this message translates to:
  /// **'Network log'**
  String get debugNetworkLog;

  /// No description provided for @debugRequestCount.
  ///
  /// In en, this message translates to:
  /// **'{count} requests'**
  String debugRequestCount(int count);

  /// No description provided for @debugNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get debugNoRequests;

  /// No description provided for @debugClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get debugClear;

  /// No description provided for @debugSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get debugSync;

  /// No description provided for @debugPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get debugPending;

  /// No description provided for @debugLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get debugLastSynced;

  /// No description provided for @debugNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get debugNever;

  /// No description provided for @debugSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get debugSyncNow;

  /// No description provided for @debugFlags.
  ///
  /// In en, this message translates to:
  /// **'Remote config'**
  String get debugFlags;

  /// No description provided for @debugNoFlags.
  ///
  /// In en, this message translates to:
  /// **'No flags'**
  String get debugNoFlags;

  /// No description provided for @debugRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get debugRefresh;

  /// No description provided for @debugTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get debugTools;

  /// No description provided for @debugTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Show a test notification'**
  String get debugTestNotification;

  /// No description provided for @debugTestCrash.
  ///
  /// In en, this message translates to:
  /// **'Send a test crash report'**
  String get debugTestCrash;

  /// No description provided for @debugTestCrashSent.
  ///
  /// In en, this message translates to:
  /// **'Test crash report sent (if crash reports are on)'**
  String get debugTestCrashSent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
