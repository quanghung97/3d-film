import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/iap/in_app_purchase_service.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  test(
    'queries exactly the approved Store products and preserves localized prices',
    () async {
      final client = _FakeStoreClient(
        products: [
          ProductDetails(
            id: StoreProductId.monthly.wireValue,
            title: 'Monthly plan',
            description: 'Monthly subscription',
            price: '€9,99',
            rawPrice: 9.99,
            currencyCode: 'EUR',
          ),
          ProductDetails(
            id: StoreProductId.annual.wireValue,
            title: 'Yearly plan',
            description: 'Yearly subscription',
            price: '€99,99',
            rawPrice: 99.99,
            currencyCode: 'EUR',
          ),
        ],
      );
      final service = InAppPurchaseService(
        client: client,
        platform: TargetPlatform.iOS,
      );
      addTearDown(service.dispose);

      final products = await service.queryProducts();

      expect(client.queriedIdentifiers, {
        StoreProductId.monthly.wireValue,
        StoreProductId.annual.wireValue,
      });
      expect(products.map((product) => product.productId), [
        StoreProductId.monthly,
        StoreProductId.annual,
      ]);
      expect(products.map((product) => product.priceDisplay), [
        '€9,99',
        '€99,99',
      ]);
    },
  );

  test('rejects an unavailable or incomplete Store catalog', () async {
    final client = _FakeStoreClient(available: false, products: const []);
    final service = InAppPurchaseService(
      client: client,
      platform: TargetPlatform.iOS,
    );
    addTearDown(service.dispose);

    await expectLater(
      service.queryProducts(),
      throwsA(isA<IapStoreException>()),
    );
  });

  test(
    'waits for the terminal restore stream result before returning',
    () async {
      final client = _FakeStoreClient(products: _products());
      final service = InAppPurchaseService(
        client: client,
        platform: TargetPlatform.iOS,
      );
      addTearDown(service.dispose);

      final restore = service.restorePurchases();
      await client.restoreStarted.future;
      var completed = false;
      restore.then((_) => completed = true);
      await Future<void>.delayed(Duration.zero);
      expect(completed, isFalse);

      client.emit([
        _purchase(
          StoreProductId.monthly.wireValue,
          PurchaseStatus.restored,
          'restore-proof',
        ),
      ]);
      client.emit(const []);

      final restored = await restore;
      expect(restored, hasLength(1));
      expect(restored.single.productId, StoreProductId.monthly);
      expect(restored.single.receiptData, 'restore-proof');
    },
  );

  test(
    'uses Android replacement parameters when a current Store subscription exists',
    () async {
      final oldPurchase = _googlePurchase(
        StoreProductId.monthly.wireValue,
        'old-token',
      );
      final client = _FakeStoreClient(
        products: _products(),
        pastPurchases: [oldPurchase],
      );
      final service = InAppPurchaseService(
        client: client,
        platform: TargetPlatform.android,
      );
      addTearDown(service.dispose);

      await service.queryProducts();
      await service.changeSubscription(
        const IapProduct(
          productId: StoreProductId.annual,
          title: 'Yearly',
          priceDisplay: '€99,99',
        ),
      );

      final purchaseParam = client.lastPurchaseParam;
      expect(purchaseParam, isA<GooglePlayPurchaseParam>());
      final googleParam = purchaseParam! as GooglePlayPurchaseParam;
      expect(googleParam.productDetails.id, StoreProductId.annual.wireValue);
      expect(
        googleParam.changeSubscriptionParam?.oldPurchaseDetails,
        same(oldPurchase),
      );
    },
  );
}

List<ProductDetails> _products() => [
  ProductDetails(
    id: StoreProductId.monthly.wireValue,
    title: 'Monthly',
    description: '',
    price: r'$9.99',
    rawPrice: 9.99,
    currencyCode: 'USD',
  ),
  ProductDetails(
    id: StoreProductId.annual.wireValue,
    title: 'Yearly',
    description: '',
    price: r'$99.99',
    rawPrice: 99.99,
    currencyCode: 'USD',
  ),
];

PurchaseDetails _purchase(
  String productId,
  PurchaseStatus status,
  String proof,
) => PurchaseDetails(
  productID: productId,
  verificationData: PurchaseVerificationData(
    localVerificationData: proof,
    serverVerificationData: proof,
    source: 'test',
  ),
  transactionDate: '1',
  status: status,
);

GooglePlayPurchaseDetails _googlePurchase(String productId, String token) =>
    GooglePlayPurchaseDetails(
      productID: productId,
      verificationData: PurchaseVerificationData(
        localVerificationData: token,
        serverVerificationData: token,
        source: 'test',
      ),
      transactionDate: '1',
      status: PurchaseStatus.purchased,
      billingClientPurchase: PurchaseWrapper(
        orderId: 'order-1',
        packageName: 'com.geniport.lifelight',
        purchaseTime: 1,
        purchaseToken: token,
        signature: 'signature',
        products: [productId],
        isAutoRenewing: true,
        originalJson: '{}',
        isAcknowledged: true,
        purchaseState: PurchaseStateWrapper.purchased,
      ),
    );

final class _FakeStoreClient implements IapStoreClient {
  _FakeStoreClient({
    required this.products,
    this.available = true,
    this.pastPurchases = const [],
  });

  final bool available;
  final List<ProductDetails> products;
  final List<GooglePlayPurchaseDetails> pastPurchases;
  final _purchaseController =
      StreamController<List<PurchaseDetails>>.broadcast();
  final restoreStarted = Completer<void>();
  Set<String>? queriedIdentifiers;
  PurchaseParam? lastPurchaseParam;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream =>
      _purchaseController.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    queriedIdentifiers = identifiers;
    return ProductDetailsResponse(
      productDetails: products,
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    lastPurchaseParam = purchaseParam;
    return true;
  }

  @override
  Future<void> restorePurchases() async {
    if (!restoreStarted.isCompleted) restoreStarted.complete();
  }

  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases() async =>
      QueryPurchaseDetailsResponse(pastPurchases: pastPurchases);

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {}

  void emit(List<PurchaseDetails> purchases) =>
      _purchaseController.add(purchases);

  Future<void> dispose() => _purchaseController.close();
}
