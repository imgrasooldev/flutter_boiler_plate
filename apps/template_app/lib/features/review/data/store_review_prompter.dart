import 'package:in_app_review/in_app_review.dart';
import 'package:kit_core/kit_core.dart';

/// Google Play / App Store rating dialog through `in_app_review`.
class StoreReviewPrompter implements ReviewPrompter {
  /// [appStoreId] is the number in your App Store URL (`id123456789`);
  /// iOS needs it to open the store page. Android uses the package name.
  const new({this.appStoreId});

  final String? appStoreId;

  @override
  Future<void> requestReview() async {
    final review = InAppReview.instance;
    if (await review.isAvailable()) await review.requestReview();
  }

  @override
  Future<void> openStoreListing() =>
      InAppReview.instance.openStoreListing(appStoreId: appStoreId);
}
