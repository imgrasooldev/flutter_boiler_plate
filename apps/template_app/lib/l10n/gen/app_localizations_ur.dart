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
}
