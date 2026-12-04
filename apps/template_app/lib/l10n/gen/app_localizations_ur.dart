// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'فلٹر کِٹ';

  @override
  String get navNotes => 'نوٹس';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get notesTitle => 'نوٹس';

  @override
  String get notesSearchHint => 'نوٹس تلاش کریں';

  @override
  String get notesEmptyTitle => 'ابھی کوئی نوٹ نہیں';

  @override
  String get notesEmptyMessage =>
      'آپ کے نوٹس اسی فون پر رہتے ہیں اور انٹرنیٹ کے بغیر چلتے ہیں۔';

  @override
  String get notesNoResults => 'تلاش سے کچھ نہیں ملا';

  @override
  String get noteNew => 'نیا نوٹ';

  @override
  String get noteEdit => 'نوٹ بدلیں';

  @override
  String get noteUntitled => 'بے عنوان';

  @override
  String get noteTitleLabel => 'عنوان';

  @override
  String get noteBodyLabel => 'کچھ لکھیں…';

  @override
  String get noteSaved => 'نوٹ محفوظ ہو گیا';

  @override
  String get noteDeleted => 'نوٹ مٹا دیا گیا';

  @override
  String get noteDeleteTitle => 'یہ نوٹ مٹا دیں؟';

  @override
  String get noteDeleteMessage => 'یہ واپس نہیں ہو سکے گا۔';

  @override
  String get noteTitleRequired => 'نوٹ کا عنوان لکھیں';

  @override
  String noteTitleTooLong(int max) {
    return 'عنوان $max حروف سے کم رکھیں';
  }

  @override
  String get actionSave => 'محفوظ کریں';

  @override
  String get actionDelete => 'مٹائیں';

  @override
  String get actionCancel => 'رہنے دیں';

  @override
  String get actionRetry => 'دوبارہ کوشش کریں';

  @override
  String get actionRefresh => 'تازہ کریں';

  @override
  String get errorGeneric => 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔';

  @override
  String get errorOffline => 'انٹرنیٹ نہیں ہے۔ کنکشن دیکھیں۔';

  @override
  String get errorTimeout => 'سرور جواب دینے میں دیر کر رہا ہے۔';

  @override
  String get errorServer => 'سرور میں مسئلہ ہے۔ تھوڑی دیر بعد کوشش کریں۔';

  @override
  String get errorSession => 'آپ کا سیشن ختم ہو گیا۔ دوبارہ لاگ اِن کریں۔';

  @override
  String get errorNotFound => 'یہ چیز اب موجود نہیں۔';

  @override
  String get errorConflict =>
      'یہ کسی اور ڈیوائس پر بدلا گیا۔ تازہ کر کے دوبارہ کوشش کریں۔';

  @override
  String get errorStorage => 'اس فون پر محفوظ نہیں ہو سکا۔ کیا جگہ بھر گئی ہے؟';

  @override
  String get errorValidation => 'نشان زدہ خانے دیکھیں۔';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get settingsAppearance => 'شکل و صورت';

  @override
  String get settingsTheme => 'تھیم';

  @override
  String get themeSystem => 'سسٹم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'گہرا';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get languageSystem => 'سسٹم';

  @override
  String get settingsData => 'ڈیٹا';

  @override
  String get dataModeOffline => 'آف لائن — ڈیٹا اسی فون پر';

  @override
  String get dataModeOnline => 'آن لائن — ڈیٹا سرور پر';

  @override
  String get dataModeHybrid => 'ہائبرڈ — آف لائن چلے، نیٹ آنے پر سنک';

  @override
  String get syncNow => 'ابھی سنک کریں';

  @override
  String get syncNever => 'ابھی سنک نہیں ہوا';

  @override
  String get syncInProgress => 'سنک ہو رہا ہے…';

  @override
  String syncLastAt(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat(
      'yMMMd Hm',
      localeName,
    );
    final String timeString = timeDateFormat.format(time);

    return 'آخری سنک $timeString';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تبدیلیاں باقی',
      one: '1 تبدیلی باقی',
      zero: 'سب تبدیلیاں سنک ہو گئیں',
    );
    return '$_temp0';
  }

  @override
  String get offlineBannerOnline =>
      'آپ آف لائن ہیں۔ کچھ کاموں کے لیے انٹرنیٹ چاہیے۔';

  @override
  String get offlineBannerHybrid =>
      'آپ آف لائن ہیں۔ تبدیلیاں محفوظ ہیں اور بعد میں سنک ہو جائیں گی۔';

  @override
  String get settingsAccount => 'اکاؤنٹ';

  @override
  String get settingsBackup => 'بیک اپ';

  @override
  String get loginTitle => 'سائن اِن';

  @override
  String get loginEmail => 'ای میل';

  @override
  String get loginEmailInvalid => 'درست ای میل لکھیں';

  @override
  String get loginPassword => 'پاس ورڈ';

  @override
  String get loginPasswordRequired => 'اپنا پاس ورڈ لکھیں';

  @override
  String get loginSubmit => 'سائن اِن';

  @override
  String get loginWrongCredentials => 'ای میل یا پاس ورڈ غلط ہے۔';

  @override
  String get signOut => 'سائن آؤٹ';

  @override
  String get signOutTitle => 'سائن آؤٹ کریں؟';

  @override
  String get signOutMessage =>
      'ایپ استعمال کرنے کے لیے دوبارہ سائن اِن کرنا ہوگا۔';

  @override
  String get onboarding1Title => 'تیز اور آسان';

  @override
  String get onboarding1Body => 'ہر چیز بس ایک ٹیپ کی دوری پر۔';

  @override
  String get onboarding2Title => 'انٹرنیٹ کے بغیر بھی';

  @override
  String get onboarding2Body =>
      'آف لائن کام جاری رکھیں۔ آپ کا ڈیٹا ڈیوائس پر محفوظ ہے۔';

  @override
  String get onboarding3Title => 'آپ کا اور نجی';

  @override
  String get onboarding3Body => 'آپ کا ڈیٹا محفوظ اور آپ کے اختیار میں ہے۔';

  @override
  String get onboardingSkip => 'چھوڑیں';

  @override
  String get onboardingNext => 'اگلا';

  @override
  String get onboardingStart => 'شروع کریں';

  @override
  String get backupExport => 'فائل میں بیک اپ';

  @override
  String get backupExportHint =>
      'سارا ڈیٹا محفوظ کریں اور فائل سنبھال کر رکھیں۔';

  @override
  String get backupRestore => 'فائل سے واپس لائیں';

  @override
  String get backupRestoreHint => 'اس ڈیوائس کا ڈیٹا بیک اپ سے بدل دیں۔';

  @override
  String get backupRestoreTitle => 'سارا ڈیٹا بدل دیں؟';

  @override
  String get backupRestoreMessage =>
      'اس ڈیوائس کی ہر چیز بیک اپ سے بدل جائے گی۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String backupRestored(int rows) {
    return '$rows ریکارڈ واپس آ گئے';
  }

  @override
  String get updateRequiredTitle => 'اپ ڈیٹ ضروری ہے';

  @override
  String get updateRequiredMessage =>
      'یہ ورژن اب نہیں چلتا۔ جاری رکھنے کے لیے اپ ڈیٹ کریں۔';

  @override
  String get updateNow => 'اپ ڈیٹ';

  @override
  String get updateAvailable => 'نیا ورژن آ گیا ہے';

  @override
  String get updateLater => 'بعد میں';

  @override
  String get settingsSecurity => 'حفاظت';

  @override
  String get settingsNotifications => 'اطلاعات';

  @override
  String get appLockSwitch => 'فنگر پرنٹ یا چہرے سے لاک';

  @override
  String get appLockHint =>
      'ایپ کھلنے پر یا 30 سیکنڈ بعد واپس آنے پر ان لاک مانگیں۔';

  @override
  String get appLockUnavailable =>
      'اس ڈیوائس پر فنگر پرنٹ، چہرہ یا پن لاک نہیں ہے۔';

  @override
  String get appLockTitle => 'ایپ لاک ہے';

  @override
  String get appLockUnlock => 'ان لاک کریں';

  @override
  String get appLockReason => 'جاری رکھنے کے لیے ان لاک کریں';

  @override
  String get notificationsAllow => 'اطلاعات کی اجازت دیں';

  @override
  String get notificationsAllowed => 'اطلاعات آن ہیں';

  @override
  String get notificationsDenied =>
      'اطلاعات بند ہیں۔ سسٹم سیٹنگز سے آن کر سکتے ہیں۔';

  @override
  String get notificationsTest => 'آزمائشی یاد دہانی بھیجیں';

  @override
  String get notificationsTestHint =>
      '5 سیکنڈ میں آئے گی، چاہے ایپ بند کر دیں۔';

  @override
  String get notificationsTestScheduled =>
      'یاد دہانی 5 سیکنڈ بعد کے لیے لگ گئی';

  @override
  String get notificationsTestTitle => 'کام کر رہا ہے!';

  @override
  String get notificationsTestBody => 'سیٹنگز کھولنے کے لیے ٹیپ کریں۔';

  @override
  String get deleteAccount => 'اکاؤنٹ ختم کریں';

  @override
  String get deleteAccountTitle => 'اپنا اکاؤنٹ ختم کریں؟';

  @override
  String get deleteAccountMessage =>
      'آپ کا اکاؤنٹ اور اس کا ڈیٹا سرور اور اس ڈیوائس سے ہٹا دیا جائے گا۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get settingsPrivacy => 'پرائیویسی';

  @override
  String get settingsAbout => 'ایپ کے بارے میں';

  @override
  String get privacyAnalytics => 'استعمال کے اعداد و شمار بھیجیں';

  @override
  String get privacyAnalyticsHint =>
      'گمنام اسکرینز اور کام، ایپ بہتر بنانے کے لیے۔';

  @override
  String get privacyCrashReports => 'خرابی کی رپورٹ بھیجیں';

  @override
  String get privacyCrashReportsHint =>
      'کچھ ٹوٹنے پر تکنیکی تفصیل۔ کوئی ذاتی ڈیٹا نہیں۔';

  @override
  String get aboutPrivacyPolicy => 'پرائیویسی پالیسی';

  @override
  String get aboutTerms => 'استعمال کی شرائط';

  @override
  String get aboutLicenses => 'اوپن سورس لائسنس';

  @override
  String get aboutVersion => 'ورژن';

  @override
  String get reviewSection => 'رائے';

  @override
  String get reviewRateApp => 'ایپ کو ریٹ کریں';

  @override
  String get reviewRateAppHint =>
      'آپ کا ریویو دوسروں کو ایپ ڈھونڈنے میں مدد دیتا ہے';

  @override
  String get notificationsWhy =>
      'ہم نوٹیفکیشن صرف آپ کی اپنی لگائی یاد دہانیوں کے لیے استعمال کرتے ہیں۔ آپ انہیں کبھی بھی بند کر سکتے ہیں۔';

  @override
  String get permissionContinue => 'جاری رکھیں';

  @override
  String get permissionNotNow => 'ابھی نہیں';

  @override
  String get permissionBlocked =>
      'یہ اجازت بند ہے۔ آپ اسے اس ایپ کی سسٹم سیٹنگز میں کھول سکتے ہیں۔';

  @override
  String get permissionOpenSettings => 'سیٹنگز کھولیں';

  @override
  String get debugMenu => 'ڈیولپر مینو';

  @override
  String get debugMenuHint =>
      'سرور، نیٹ ورک لاگ، سنک اور ٹیسٹ ٹولز۔ پروڈکشن بلڈ میں نہیں۔';

  @override
  String get debugBuild => 'بلڈ';

  @override
  String get debugEnvironment => 'انوائرنمنٹ';

  @override
  String get debugDataMode => 'ڈیٹا موڈ';

  @override
  String get debugServer => 'سرور';

  @override
  String get debugBaseUrl => 'API بیس URL';

  @override
  String get debugBaseUrlHint => 'خالی = env فائل والا';

  @override
  String get debugMockServer => 'موک سرور';

  @override
  String get debugMockServerHint =>
      'ہر درخواست کا جواب میموری سے، بیک اینڈ کی ضرورت نہیں';

  @override
  String get debugSave => 'محفوظ کریں';

  @override
  String get debugReset => 'ری سیٹ';

  @override
  String get debugRestartToApply =>
      'محفوظ ہو گیا۔ لاگو کرنے کے لیے ایپ دوبارہ کھولیں۔';

  @override
  String get debugSlowNetwork => 'سست نیٹ ورک (2 سیکنڈ)';

  @override
  String get debugFlakyNetwork => 'کمزور نیٹ ورک (30% ناکام)';

  @override
  String get debugClearMockData => 'موک سرور کا ڈیٹا صاف کریں';

  @override
  String get debugCleared => 'صاف ہو گیا';

  @override
  String get debugNetworkLog => 'نیٹ ورک لاگ';

  @override
  String debugRequestCount(int count) {
    return '$count درخواستیں';
  }

  @override
  String get debugNoRequests => 'ابھی کوئی درخواست نہیں';

  @override
  String get debugClear => 'صاف کریں';

  @override
  String get debugSync => 'سنک';

  @override
  String get debugPending => 'سنک کے انتظار میں';

  @override
  String get debugLastSynced => 'آخری سنک';

  @override
  String get debugNever => 'کبھی نہیں';

  @override
  String get debugSyncNow => 'ابھی سنک کریں';

  @override
  String get debugFlags => 'ریموٹ کنفگ';

  @override
  String get debugNoFlags => 'کوئی فلیگ نہیں';

  @override
  String get debugRefresh => 'تازہ کریں';

  @override
  String get debugTools => 'ٹولز';

  @override
  String get debugTestNotification => 'ٹیسٹ نوٹیفکیشن دکھائیں';

  @override
  String get debugTestCrash => 'ٹیسٹ کریش رپورٹ بھیجیں';

  @override
  String get debugTestCrashSent =>
      'ٹیسٹ کریش رپورٹ بھیج دی (اگر کریش رپورٹس آن ہیں)';
}
