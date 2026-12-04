import 'dart:async';

import '../result/result.dart';

/// Something the user can buy, as the store shows it (price already in the
/// user's currency).
class Product {
  const new({
    required this.id,
    required this.title,
    required this.price,
    this.isSubscription = false,
  });

  /// The id you created in Play Console / App Store Connect.
  final String id;
  final String title;

  /// Ready to show, for example `$4.99` or `Rs 1,400`.
  final String price;
  final bool isSubscription;
}

/// A finished store payment, before your server has checked it.
class Purchase {
  const new({
    required this.productId,
    required this.verificationData,
    required this.source,
  });

  final String productId;

  /// Purchase token (Play) or signed transaction (App Store) — send this to
  /// your server; never unlock anything on the phone's word alone.
  final String verificationData;

  /// `google_play` or `app_store`.
  final String source;
}

/// In-app purchases and subscriptions behind an interface. Opt-in: the kit
/// registers [NoBilling]; an app that sells something adds an adapter over
/// `in_app_purchase` (docs/billing.md). Screens only see this interface.
///
/// The flow the stores require:
/// 1. [products] → show the store's prices (never hard-code them).
/// 2. [buy] → the store's own payment sheet.
/// 3. Each new [Purchase] on [purchases] → your server verifies it with
///    Google / Apple and grants access (`POST /v1/billing/verify`).
/// 4. [complete] → tells the store it was delivered (unfinished purchases
///    are refunded after 3 days on Google Play).
/// 5. [restore] → a "Restore purchases" button (App Store rule).
abstract interface class Billing {
  /// `false` on web, desktop, or a device without a store account.
  Future<bool> isAvailable();

  Future<Result<List<Product>>> products(Set<String> ids);

  /// Starts the payment. The outcome arrives on [purchases].
  Future<Result<void>> buy(Product product);

  /// New and restored purchases. Listen from app start-up — a payment can
  /// finish while the app was closed.
  Stream<Purchase> get purchases;

  Future<void> complete(Purchase purchase);

  Future<void> restore();
}

/// For apps that sell nothing (the default), web and desktop.
class NoBilling implements Billing {
  const new();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<Result<List<Product>>> products(Set<String> ids) async =>
      const Result.ok([]);

  @override
  Future<Result<void>> buy(Product product) async => const Result.ok(null);

  @override
  Stream<Purchase> get purchases => const Stream.empty();

  @override
  Future<void> complete(Purchase purchase) async {}

  @override
  Future<void> restore() async {}
}

/// Scripted store for tests: [buy] immediately emits a purchase.
class FakeBilling implements Billing {
  new(this.catalogue);

  final List<Product> catalogue;
  final completed = <String>[];
  final _purchases = StreamController<Purchase>.broadcast();

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<Result<List<Product>>> products(Set<String> ids) async => Result.ok([
    for (final p in catalogue)
      if (ids.contains(p.id)) p,
  ]);

  @override
  Future<Result<void>> buy(Product product) async {
    _purchases.add(
      Purchase(
        productId: product.id,
        verificationData: 'fake-token-${product.id}',
        source: 'fake',
      ),
    );
    return const Result.ok(null);
  }

  @override
  Stream<Purchase> get purchases => _purchases.stream;

  @override
  Future<void> complete(Purchase purchase) async =>
      completed.add(purchase.productId);

  @override
  Future<void> restore() async {}

  Future<void> dispose() => _purchases.close();
}
