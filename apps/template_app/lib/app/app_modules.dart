import 'package:kit_app/kit_app.dart';

import '../features/notes/notes_module.dart';
import '../features/settings/settings_module.dart';

/// The whole app, feature by feature. Order = bottom-navigation order.
///
/// Add a feature: generate it (`mason make feature`), then add one line here.
/// Remove a feature: delete its line and folder.
const List<FeatureModule> appModules = [NotesModule(), SettingsModule()];
