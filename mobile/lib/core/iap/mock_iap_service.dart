import 'dart:async';

import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/iap/iap_product_enum.dart';

/// Mock [IIapService] used until a real store integration lands.
///
/// TODO(replace-store-ids): replace with a real `in_app_purchase`-backed
/// implementation; the single swap point is the DI registration in
/// `iap_module.dart`.
class MockIapService implements IIapService {
  final _purchaseController = StreamController<IapPurchase>.broadcast();

  @override
  Stream<IapPurchase> get purchaseUpdates => _purchaseController.stream;

  @override
  Future<List<IapProduct>> queryProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return AppSubscriptionProduct.values
        .map(
          (p) => IapProduct(
            id: p.id,
            // The mock uses the enum name as a non-user-facing fallback. The
            // paywall resolves known plans through AppLocalizations.
            title: p.name,
            priceDisplay: p.priceDisplay,
          ),
        )
        .toList();
  }

  @override
  Future<void> buy(IapProduct product) async {
    _purchaseController.add(
      IapPurchase(status: IapPurchaseStatus.pending, productId: product.id),
    );
    await Future<void>.delayed(const Duration(milliseconds: 800));
    _purchaseController.add(
      IapPurchase(
        status: IapPurchaseStatus.purchased,
        productId: product.id,
        receiptData: 'mock-receipt-${product.id}',
      ),
    );
  }

  @override
  Future<void> restorePurchases() async {
    // Mock: nothing was ever purchased on this device, so restoring is a
    // no-op that completes immediately with no purchase update.
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}
