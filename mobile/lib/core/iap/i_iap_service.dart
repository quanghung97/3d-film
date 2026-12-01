/// In-app purchase abstraction over the platform Store.
library;

import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';

/// The lifecycle state of a single store purchase.
enum IapPurchaseStatus { pending, purchased, restored, error, canceled }

/// A purchasable product as surfaced by the Store.
class IapProduct {
  const IapProduct({
    required this.productId,
    required this.title,
    required this.priceDisplay,
    this.rawPrice = 0,
    this.currencyCode = '',
    this.trialDescription,
  });

  /// Exact approved Store product identifier.
  final StoreProductId productId;

  /// Wire identifier used by the platform Store.
  String get id => productId.wireValue;

  /// Human-readable product title.
  final String title;

  /// Store-formatted price string including the currency symbol.
  final String priceDisplay;

  /// Numeric Store price in [currencyCode] units for revenue and savings.
  ///
  /// Product prices use [priceDisplay]; comparative savings use this amount.
  /// Defaults to `0` to suppress analytics and savings without a Store amount.
  final double rawPrice;

  /// ISO-4217 code matching [rawPrice], e.g. `USD`. Empty when the Store did
  /// not report one; Firebase rejects a value without its currency, so the
  /// purchase event is skipped in that case.
  final String currencyCode;

  /// Optional free-trial copy (e.g. `3-day free trial`); null when no trial.
  final String? trialDescription;
}

/// The outcome of a purchase flow.
class IapPurchase {
  const IapPurchase({
    required this.status,
    required this.provider,
    required this.productId,
    this.receiptData = '',
    this.transactionId,
  });

  /// Lifecycle status reported by the Store.
  final IapPurchaseStatus status;

  /// Store provider that produced the proof, when the platform is supported.
  final StorePaymentProvider? provider;

  /// Approved product represented by this update; null for an unknown product.
  final StoreProductId? productId;

  /// Signed receipt / server-verification token — empty for the mock.
  final String receiptData;

  /// Store transaction identifier, used by Firebase to resolve a StoreKit 2
  /// transaction; null when the Store does not supply one.
  final String? transactionId;
}

/// Store-agnostic in-app purchase API.
abstract interface class IIapService {
  /// Look up store details for the catalog.
  Future<List<IapProduct>> queryProducts();

  /// Purchase updates surface here; listen before calling [buy].
  Stream<IapPurchase> get purchaseUpdates;

  /// Start a purchase for [product].
  Future<void> buy(IapProduct product);

  /// Start a Store-managed change from the current subscription to [product].
  Future<void> changeSubscription(IapProduct product);

  /// Restore previously purchased products and wait for the terminal result.
  Future<List<IapPurchase>> restorePurchases();

  /// Complete/acknowledge [purchase] after the backend has accepted it.
  Future<void> completePurchase(IapPurchase purchase);
}
