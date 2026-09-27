part of 'paywall_bloc.dart';

@freezed
sealed class PaywallEvent with _$PaywallEvent {
  /// Loads the store catalog (products requested from `IIapService`).
  const factory PaywallEvent.productsRequested() = PaywallProductsRequested;

  /// The paywall became visible, opened by [trigger] (Sheet 1 #36).
  const factory PaywallEvent.viewed(PaywallTrigger trigger) = PaywallViewed;

  /// Marks [productId] as the chosen Store product to purchase.
  const factory PaywallEvent.planSelected(StoreProductId productId) =
      PaywallPlanSelected;

  /// Starts the purchase for the selected plan.
  const factory PaywallEvent.purchaseRequested() = PaywallPurchaseRequested;

  /// Internal: a purchase update arrived on `iap.purchaseUpdates`.
  const factory PaywallEvent.purchaseUpdated(IapPurchase purchase) =
      PaywallPurchaseUpdated;

  /// Restores prior purchases.
  const factory PaywallEvent.restoreRequested() = PaywallRestoreRequested;
}
