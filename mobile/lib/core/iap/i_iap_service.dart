/// In-app purchase abstraction. TODO(replace-store-ids): swap `MockIapService`
/// for a real implementation wrapping the `in_app_purchase` plugin once store
/// products exist — the DI registration in `iap_module.dart` is the single
/// swap-in point.
library;

/// The lifecycle state of a single store purchase.
enum IapPurchaseStatus { pending, purchased, restored, error, canceled }

/// A purchasable product as surfaced by the store (or the mock).
class IapProduct {
  const IapProduct({
    required this.id,
    required this.title,
    required this.priceDisplay,
    this.trialDescription,
  });

  /// Store product identifier.
  final String id;

  /// Human-readable product title.
  final String title;

  /// Store-formatted price string including the currency symbol.
  final String priceDisplay;

  /// Optional free-trial copy (e.g. `3-day free trial`); null when no trial.
  final String? trialDescription;
}

/// The outcome of a purchase flow.
class IapPurchase {
  const IapPurchase({
    required this.status,
    required this.productId,
    this.receiptData = '',
  });

  final IapPurchaseStatus status;
  final String productId;

  /// Signed receipt / server-verification token — empty for the mock.
  final String receiptData;
}

/// Store-agnostic in-app purchase API.
abstract interface class IIapService {
  /// Look up store details for the catalog.
  Future<List<IapProduct>> queryProducts();

  /// Purchase updates surface here; listen before calling [buy].
  Stream<IapPurchase> get purchaseUpdates;

  /// Start a purchase for [product].
  Future<void> buy(IapProduct product);

  /// Restore previously purchased products.
  Future<void> restorePurchases();
}
