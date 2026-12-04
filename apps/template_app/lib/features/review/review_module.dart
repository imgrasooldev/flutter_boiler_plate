import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import '../../l10n/l10n.dart';
import 'data/store_review_prompter.dart';
import 'presentation/rate_app_section.dart';

/// Store rating: a "Rate this app" row in Settings and the native rating
/// dialog at good moments.
///
/// Features ask for it after a happy moment, only if this module is in the
/// app (see `notes_module.dart`):
///
/// ```dart
/// onSaved: di.isRegistered<AppReview>() ? di<AppReview>().significantEvent : null
/// ```
///
/// Remove this module (and `in_app_review` from pubspec) if the app should
/// never ask. Set `APP_STORE_ID` in `env/*.json` for iOS.
class ReviewModule extends FeatureModule {
  const new();

  static const _appStoreId = String.fromEnvironment('APP_STORE_ID');

  @override
  String get name => 'review';

  @override
  void register(GetIt di, AppConfig config) => di.registerLazySingleton(
    () => AppReview(
      prefs: di(),
      clock: di(),
      prompter: _storeAvailable
          ? const StoreReviewPrompter(
              // Compile-time value: empty here, set per build in env/*.json.
              // ignore: avoid_redundant_argument_values
              appStoreId: _appStoreId == '' ? null : _appStoreId,
            )
          : const NoReviewPrompter(),
    ),
  );

  static bool get _storeAvailable =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  @override
  Future<void> initialize(GetIt di) => di<AppReview>().load();

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    if (_storeAvailable)
      SettingsSection(
        title: (context) => context.l10n.reviewSection,
        order: 90,
        builder: (_) => RateAppSection(review: di()),
      ),
  ];
}
