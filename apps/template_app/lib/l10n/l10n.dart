import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// `context.l10n.notesTitle` instead of `AppLocalizations.of(context).…`.
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Use this instead of `AppLocalizations.localizationsDelegates`.
///
/// The generated list points at the old `flutter/material` translations,
/// but the widgets come from `material_ui` / `cupertino_ui`, which look up
/// their own. Without these, built-in texts (date picker, Back, Paste…) are
/// missing and a language such as Urdu fails to open.
const List<LocalizationsDelegate<Object?>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
];
