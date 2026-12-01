import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';

/// The small platform boundary needed to keep Store behavior testable.
abstract interface class IapStoreClient {
  /// Stream of native Store purchase batches.
  Stream<List<PurchaseDetails>> get purchaseStream;

  /// Whether the native Store is available on this device.
  Future<bool> isAvailable();

  /// Queries the exact identifiers requested by the paywall.
  Future<ProductDetailsResponse> queryProductDetails(Set<String> identifiers);

  /// Starts a non-consumable or subscription purchase.
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam});

  /// Requests restoration from the native Store.
  Future<void> restorePurchases();

  /// Reads current Android subscriptions for a subscription replacement.
  Future<QueryPurchaseDetailsResponse> queryPastPurchases();

  /// Completes or acknowledges a terminal native purchase.
  Future<void> completePurchase(PurchaseDetails purchase);
}

/// Production adapter for the `in_app_purchase` plugin.
final class InAppPurchaseStoreClient implements IapStoreClient {
  InAppPurchaseStoreClient(this._store);

  final InAppPurchase _store;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _store.purchaseStream;

  @override
  Future<bool> isAvailable() => _store.isAvailable();

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> identifiers) =>
      _store.queryProductDetails(identifiers);

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) =>
      _store.buyNonConsumable(purchaseParam: purchaseParam);

  @override
  Future<void> restorePurchases() => _store.restorePurchases();

  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases() => _store
      .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
      .queryPastPurchases();

  @override
  Future<void> completePurchase(PurchaseDetails purchase) =>
      _store.completePurchase(purchase);
}

/// A Store failure safe to translate at the presentation boundary.
final class IapStoreException implements Exception {
  const IapStoreException(this.code);

  /// Stable local reason; it never contains a Store proof or token.
  final String code;

  @override
  String toString() => 'IapStoreException($code)';
}

/// Real Store-backed implementation of [IIapService].
final class InAppPurchaseService implements IIapService {
  static const _googleSubscriptionId =
      'com.geniport.astara.pro.subscription';

  InAppPurchaseService({IapStoreClient? client, TargetPlatform? platform})
    : _client = client ?? InAppPurchaseStoreClient(InAppPurchase.instance),
      _platform = platform ?? defaultTargetPlatform {
    _purchaseSubscription = _client.purchaseStream.listen(_onPurchaseBatch);
  }

  final IapStoreClient _client;
  final TargetPlatform _platform;
  final _purchaseController = StreamController<IapPurchase>.broadcast();
  final _productDetails = <StoreProductId, ProductDetails>{};
  final _purchaseDetails = <IapPurchase, PurchaseDetails>{};
  final _mappedPurchases = <String, IapPurchase>{};
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  Completer<List<IapPurchase>>? _restoreCompleter;
  List<IapPurchase> _restoredPurchases = [];

  @override
  Stream<IapPurchase> get purchaseUpdates => _purchaseController.stream;

  @override
  Future<List<IapProduct>> queryProducts() async {
    _assertSupportedPlatform();
    if (!await _client.isAvailable()) {
      throw const IapStoreException('store_unavailable');
    }

    final response = await _client.queryProductDetails(
      _platform == TargetPlatform.android
          ? {_googleSubscriptionId}
          : StoreProductId.values.map((product) => product.wireValue).toSet(),
    );
    if (response.error != null || response.notFoundIDs.isNotEmpty) {
      throw const IapStoreException('store_catalog_unavailable');
    }

    final detailsByProduct = <StoreProductId, ProductDetails>{};
    for (final details in response.productDetails) {
      final product = _platform == TargetPlatform.android
          ? _androidBasePlan(details)
          : StoreProductId.fromWireValue(details.id);
      if (product != null) detailsByProduct[product] = details;
    }
    if (detailsByProduct.length != StoreProductId.values.length) {
      throw const IapStoreException('store_catalog_incomplete');
    }

    _productDetails
      ..clear()
      ..addAll(detailsByProduct);
    return StoreProductId.values
        .map(
          (product) => IapProduct(
            productId: product,
            title: detailsByProduct[product]!.title,
            priceDisplay: detailsByProduct[product]!.price,
            rawPrice: detailsByProduct[product]!.rawPrice,
            currencyCode: detailsByProduct[product]!.currencyCode,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> buy(IapProduct product) async {
    final details = _productDetails[product.productId];
    if (details == null) {
      throw const IapStoreException('store_product_not_loaded');
    }
    await _startPurchase(
      _platform == TargetPlatform.android
          ? GooglePlayPurchaseParam(productDetails: details)
          : PurchaseParam(productDetails: details),
    );
  }

  @override
  Future<void> changeSubscription(IapProduct product) async {
    final details = _productDetails[product.productId];
    if (details == null) {
      throw const IapStoreException('store_product_not_loaded');
    }

    if (_platform != TargetPlatform.android) {
      // StoreKit uses the configured subscription group when the target is
      // purchased. The Store, not the client, decides whether it is scheduled.
      await _startPurchase(PurchaseParam(productDetails: details));
      return;
    }

    final response = await _client.queryPastPurchases();
    if (response.error != null) {
      throw const IapStoreException('store_current_purchase_unavailable');
    }
    final current = response.pastPurchases
        .where(
          (purchase) =>
              (_platform == TargetPlatform.android
                  ? purchase.productID == _googleSubscriptionId
                  : StoreProductId.fromWireValue(purchase.productID) != null) &&
              (purchase.status == PurchaseStatus.purchased ||
                  purchase.status == PurchaseStatus.restored),
        )
        .firstOrNull;
    if (current == null) {
      await _startPurchase(GooglePlayPurchaseParam(productDetails: details));
      return;
    }

    await _startPurchase(
      GooglePlayPurchaseParam(
        productDetails: details,
        changeSubscriptionParam: ChangeSubscriptionParam(
          oldPurchaseDetails: current,
          replacementMode: ReplacementMode.withTimeProration,
        ),
      ),
    );
  }

  @override
  Future<List<IapPurchase>> restorePurchases() async {
    _assertSupportedPlatform();

    if (_platform == TargetPlatform.android) {
      await _client.restorePurchases();
      final response = await _client.queryPastPurchases();
      if (response.error != null) {
        throw const IapStoreException('store_restore_failed');
      }
      return response.pastPurchases
          .where(
            (purchase) =>
                (_platform == TargetPlatform.android
                    ? purchase.productID == _googleSubscriptionId
                    : StoreProductId.fromWireValue(purchase.productID) !=
                          null) &&
                (purchase.status == PurchaseStatus.purchased ||
                    purchase.status == PurchaseStatus.restored),
          )
          .map(_mapPurchase)
          .toList(growable: false);
    }

    final completer = Completer<List<IapPurchase>>();
    _restoreCompleter = completer;
    _restoredPurchases = [];
    try {
      await _client.restorePurchases();
      return await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw const IapStoreException('store_restore_timeout'),
      );
    } finally {
      if (identical(_restoreCompleter, completer)) _restoreCompleter = null;
    }
  }

  @override
  Future<void> completePurchase(IapPurchase purchase) async {
    final details = _purchaseDetails[purchase];
    if (details == null) {
      throw const IapStoreException('store_purchase_not_found');
    }
    await _client.completePurchase(details);
  }

  Future<void> _startPurchase(PurchaseParam purchaseParam) async {
    final started = await _client.buyNonConsumable(
      purchaseParam: purchaseParam,
    );
    if (!started) throw const IapStoreException('store_purchase_not_started');
  }

  void _onPurchaseBatch(List<PurchaseDetails> purchases) {
    for (final details in purchases) {
      final purchase = _mapPurchase(details);
      _purchaseController.add(purchase);
      if (_restoreCompleter != null &&
          details.status == PurchaseStatus.restored) {
        _restoredPurchases.add(purchase);
      }
    }
    final completer = _restoreCompleter;
    if (purchases.isEmpty && completer != null && !completer.isCompleted) {
      completer.complete(List.unmodifiable(_restoredPurchases));
    }
  }

  IapPurchase _mapPurchase(PurchaseDetails details) {
    final productId = _platform == TargetPlatform.android
        ? null
        : StoreProductId.fromWireValue(details.productID);
    final key = [
      details.status.name,
      details.purchaseID ?? '',
      details.productID,
      details.verificationData.serverVerificationData,
    ].join('|');
    final existing = _mappedPurchases[key];
    if (existing != null) {
      _purchaseDetails[existing] = details;
      return existing;
    }

    final purchase = IapPurchase(
      status: _status(details.status),
      provider: _provider,
      productId: productId,
      receiptData: details.verificationData.serverVerificationData,
      transactionId: details.purchaseID,
    );
    _mappedPurchases[key] = purchase;
    _purchaseDetails[purchase] = details;
    return purchase;
  }

  StoreProductId? _androidBasePlan(ProductDetails details) {
    if (details is! GooglePlayProductDetails ||
        details.id != _googleSubscriptionId) {
      return null;
    }
    final index = details.subscriptionIndex;
    final offers = details.productDetails.subscriptionOfferDetails;
    if (index == null || offers == null || index >= offers.length) return null;
    final basePlanId = offers[index].basePlanId;
    for (final product in StoreProductId.values) {
      if (product.googleBasePlanId == basePlanId &&
          offers[index].offerId == null) {
        return product;
      }
    }
    return null;
  }

  IapPurchaseStatus _status(PurchaseStatus status) => switch (status) {
    PurchaseStatus.pending => IapPurchaseStatus.pending,
    PurchaseStatus.purchased => IapPurchaseStatus.purchased,
    PurchaseStatus.restored => IapPurchaseStatus.restored,
    PurchaseStatus.error => IapPurchaseStatus.error,
    PurchaseStatus.canceled => IapPurchaseStatus.canceled,
  };

  StorePaymentProvider? get _provider => switch (_platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => StorePaymentProvider.apple,
    TargetPlatform.android => StorePaymentProvider.google,
    _ => null,
  };

  void _assertSupportedPlatform() {
    if (_provider == null) {
      throw const IapStoreException('store_unsupported_platform');
    }
  }

  Future<void> dispose() async {
    await _purchaseSubscription?.cancel();
    await _purchaseController.close();
  }
}
