import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/analytics/analytics_reporting.dart';
import 'package:astara/core/analytics/ads_conversion_reporter.dart';
import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/iap/i_iap_service.dart';
import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';

part 'paywall_event.dart';
part 'paywall_state.dart';
part 'paywall_bloc.freezed.dart';

enum _PurchaseIntent { purchase, planChange, restore }

/// Drives the Paywall screen: loads Store products, verifies terminal purchase
/// updates through the backend, and completes native transactions only after a
/// Pro snapshot is accepted.
///
/// `@injectable` (factory), resolved via `sl<PaywallBloc>()` at the
/// route.
/// is wired in `iap_module.dart`, this bloc's shape (products/selection/
/// purchase/restore) stays the same — only the DI-provided service changes.
@injectable
class PaywallBloc extends Bloc<PaywallEvent, PaywallState> {
  PaywallBloc(
    this._iap,
    this._paymentRepository,
    this._analytics, {
    this.conversions,
  }) : super(const PaywallState()) {
    on<PaywallProductsRequested>(_onProductsRequested);
    on<PaywallViewed>(_onViewed);
    on<PaywallPlanSelected>(_onPlanSelected);
    on<PaywallPurchaseRequested>(_onPurchaseRequested);
    on<PaywallPurchaseUpdated>(_onPurchaseUpdated);
    on<PaywallRestoreRequested>(_onRestoreRequested);
  }

  final IIapService _iap;
  final IPaymentRepository _paymentRepository;
  final IAnalyticsService _analytics;
  final AdsConversionReporter? conversions;
  late final EventTrackingManager _eventTracking = EventTrackingManager(
    _analytics,
  );
  StreamSubscription<IapPurchase>? _purchaseSubscription;
  final _processingPurchases = <(StorePaymentProvider?, String)>{};
  final _completedPurchases = <(StorePaymentProvider?, String)>{};
  final _retryableProofs = <(StorePaymentProvider?, String), _PurchaseIntent>{};

  /// Product IDs a user-initiated `buy()`/`changeSubscription()` is waiting
  /// on. Consumed (removed) by the matching terminal purchase update.
  final _awaitingProductIds = <StoreProductId, _PurchaseIntent>{};

  /// True for the duration of an explicit restore request — covers the iOS
  /// path, where restored purchases arrive on `purchaseUpdates` *while*
  /// `restorePurchases()` is still awaiting.
  bool _restoreInFlight = false;

  /// The exact purchases a completed restore call returned — covers the
  /// Android path, where they are `add()`-ed only *after* `restorePurchases()`
  /// resolves (i.e. after [_restoreInFlight] has already been reset).
  final _awaitingRestorePurchases = <(StorePaymentProvider?, String)>{};
  final _verifiedRestores = <(StorePaymentProvider?, String)>{};
  bool _reportedView = false;

  Future<void> _onProductsRequested(
    PaywallProductsRequested event,
    Emitter<PaywallState> emit,
  ) async {
    _ensurePurchaseSubscription();
    emit(
      state.copyWith(loadProductsStatus: AppBlocStatus.loading, error: null),
    );
    try {
      final products = await _iap.queryProducts();
      final productIds = products.map((product) => product.productId).toSet();
      if (productIds.length != StoreProductId.values.length ||
          !productIds.containsAll(StoreProductId.values)) {
        throw const AppFailure(AppFailureReason.catalogUnavailable);
      }
      PaymentStateSnapshotEntity? paymentState;
      try {
        paymentState = await _paymentRepository.getEntitlement();
      } catch (_) {
        // Product display remains usable before authentication or offline; the
        // backend result is still required before any purchase is accepted.
      }
      emit(
        state.copyWith(
          loadProductsStatus: AppBlocStatus.initial,
          products: products,
          selectedProductId:
              state.selectedProductId ?? products.first.productId,
          paymentState: paymentState ?? state.paymentState,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          loadProductsStatus: AppBlocStatus.failure,
          error: _storeFailure(error, AppFailureReason.catalogUnavailable),
        ),
      );
    }
  }

  /// Sheet 1 #36 `paywall_view`.
  ///
  /// `reason` comes from [PaywallTrigger], the only provenance the paywall
  /// route carries. `quota_exhausted` therefore cannot be reported yet: no
  /// quota-blocked path opens this screen in this phase, and the Ask-quota
  /// rows (#23/#24) are not instrumented. An ordinary open is a Pro-feature
  /// open, which is what every non-onboarding entry point currently is.
  void _onViewed(PaywallViewed event, Emitter<PaywallState> emit) {
    if (_reportedView) return;
    _reportedView = true;
    unawaited(
      _eventTracking.reportPaywallViewed(switch (event.trigger) {
        PaywallTrigger.onboarding => 'onboarding',
        PaywallTrigger.ordinary => 'pro_feature',
      }),
    );
  }

  void _onPlanSelected(PaywallPlanSelected event, Emitter<PaywallState> emit) {
    emit(state.copyWith(selectedProductId: event.productId));
  }

  void _ensurePurchaseSubscription() {
    _purchaseSubscription ??= _iap.purchaseUpdates.listen(
      (purchase) => add(PaywallEvent.purchaseUpdated(purchase)),
      onError: (Object error, StackTrace st) =>
          appTalker.error('Purchase stream error', error, st),
    );
  }

  Future<void> _onPurchaseRequested(
    PaywallPurchaseRequested event,
    Emitter<PaywallState> emit,
  ) async {
    if (_awaitingProductIds.isNotEmpty ||
        _restoreInFlight ||
        _processingPurchases.isNotEmpty) {
      return;
    }
    final productId = state.selectedProductId;
    if (productId == null) return;
    final product = state.products
        .where((p) => p.productId == productId)
        .firstOrNull;
    if (product == null) return;

    _ensurePurchaseSubscription();
    final currentProductId = state.paymentState?.subscription?.currentProductId;
    _awaitingProductIds[productId] =
        currentProductId != null && state.paymentState?.isPro == true
        ? _PurchaseIntent.planChange
        : _PurchaseIntent.purchase;
    emit(state.copyWith(purchaseStatus: AppBlocStatus.loading, error: null));
    try {
      if (currentProductId != null && currentProductId != productId) {
        await _iap.changeSubscription(product);
        emit(
          state.copyWith(purchaseStatus: AppBlocStatus.initial, error: null),
        );
        return;
      }
      if (_awaitingProductIds[productId] == _PurchaseIntent.purchase) {
        unawaited(_eventTracking.reportCheckoutInitiated(productId));
      }
      await _iap.buy(product);
    } catch (error) {
      // The native call itself failed synchronously — no purchase update will
      // ever arrive for it, so nothing will consume this entry.
      _awaitingProductIds.remove(productId);
      emit(
        state.copyWith(
          purchaseStatus: AppBlocStatus.failure,
          error: _storeFailure(error, AppFailureReason.purchaseFailed),
        ),
      );
    }
  }

  Future<void> _onPurchaseUpdated(
    PaywallPurchaseUpdated event,
    Emitter<PaywallState> emit,
  ) async {
    final key = _purchaseKey(event.purchase);
    if (_processingPurchases.contains(key) ||
        _completedPurchases.contains(key)) {
      return;
    }

    final intent = _consumePurchaseIntent(event.purchase);
    if (intent == null) {
      // Not something this screen's user just bought/restored — most likely
      // a Store-queued transaction left over from before a purchase update
      // was finished natively (see _finishTransaction). Acknowledge it so it
      // stops blocking a fresh purchase, but never call the backend for it:
      // the user decides whether to buy or restore on their own.
      if (event.purchase.status == IapPurchaseStatus.purchased ||
          event.purchase.status == IapPurchaseStatus.restored) {
        await _finishTransaction(event.purchase);
      }
      return;
    }
    final isRestore =
        intent == _PurchaseIntent.restore ||
        event.purchase.status == IapPurchaseStatus.restored;

    switch (event.purchase.status) {
      case IapPurchaseStatus.purchased:
      case IapPurchaseStatus.restored:
        final provider = event.purchase.provider;
        final productId = event.purchase.productId;
        if (provider == null ||
            (productId == null && provider != StorePaymentProvider.google) ||
            event.purchase.receiptData.trim().isEmpty) {
          await _finishTransaction(event.purchase);
          _reportVerifyFailure(
            productId: productId,
            reason: AppFailureReason.purchaseFailed,
          );
          emit(
            state.copyWith(
              purchaseStatus: AppBlocStatus.failure,
              error: const AppFailure(AppFailureReason.purchaseFailed),
            ),
          );
          return;
        }
        _processingPurchases.add(key);
        emit(
          state.copyWith(purchaseStatus: AppBlocStatus.loading, error: null),
        );
        try {
          final snapshot = isRestore
              ? await _paymentRepository.restore(
                  provider: provider,
                  productRef: productId,
                  receiptData: event.purchase.receiptData,
                )
              : await _paymentRepository.verify(
                  provider: provider,
                  productRef: productId,
                  receiptData: event.purchase.receiptData,
                );
          // The backend has given a definitive verdict either way — finish the
          // Store transaction now. Leaving it unfinished keeps it queued
          // natively and blocks a fresh purchase of the same product.
          await _finishTransaction(event.purchase);
          if (!snapshot.isPro) {
            _reportVerifyFailure(
              productId: productId,
              reason: AppFailureReason.notEntitled,
            );
            emit(
              state.copyWith(
                purchaseStatus: AppBlocStatus.failure,
                error: const AppFailure(AppFailureReason.notEntitled),
                paymentState: snapshot,
              ),
            );
            return;
          }
          if (!isRestore) {
            await _reportVerifiedConversion(
              snapshot,
              event.purchase,
              provider,
              intent,
            );
          } else if (_verifiedRestores.add(key)) {
            unawaited(_eventTracking.reportRestoreSucceeded(plansRestored: 1));
          }
          emit(
            state.copyWith(
              purchaseStatus: AppBlocStatus.success,
              error: null,
              paymentState: snapshot,
            ),
          );
        } catch (error) {
          // A transport/upstream outage is not a verdict on the Store proof.
          // Keep it unfinished and expected so redelivery can verify it again.
          final failure = error is AppFailure
              ? error
              : const AppFailure(AppFailureReason.purchaseFailed);
          if (failure.reason == AppFailureReason.network ||
              failure.reason == AppFailureReason.timeout ||
              failure.reason == AppFailureReason.storeVerificationUnavailable ||
              failure.reason == AppFailureReason.paymentGatewayUnavailable) {
            _retryableProofs[key] = isRestore
                ? _PurchaseIntent.restore
                : intent;
          } else {
            await _finishTransaction(event.purchase);
          }
          _reportVerifyFailure(productId: productId, reason: failure.reason);
          emit(
            state.copyWith(
              purchaseStatus: AppBlocStatus.failure,
              error: failure,
            ),
          );
        } finally {
          _processingPurchases.remove(key);
        }
      case IapPurchaseStatus.error:
        emit(
          state.copyWith(
            purchaseStatus: AppBlocStatus.failure,
            error: const AppFailure(AppFailureReason.purchaseFailed),
          ),
        );
      case IapPurchaseStatus.canceled:
        emit(
          state.copyWith(purchaseStatus: AppBlocStatus.initial, error: null),
        );
      case IapPurchaseStatus.pending:
        emit(state.copyWith(purchaseStatus: AppBlocStatus.loading));
    }
  }

  /// Whether [purchase] is a result of a buy/restore this bloc just started,
  /// as opposed to a Store-queued transaction arriving unprompted.
  _PurchaseIntent? _consumePurchaseIntent(IapPurchase purchase) {
    final proof = _purchaseKey(purchase);
    if (_retryableProofs.containsKey(proof)) {
      if (purchase.status == IapPurchaseStatus.pending) {
        return _retryableProofs[proof];
      }
      return _retryableProofs.remove(proof);
    }
    if (purchase.status == IapPurchaseStatus.pending &&
        _awaitingRestorePurchases.contains(_purchaseKey(purchase))) {
      return _PurchaseIntent.restore;
    }
    if (_awaitingRestorePurchases.remove(_purchaseKey(purchase))) {
      return _PurchaseIntent.restore;
    }
    if (_restoreInFlight) return _PurchaseIntent.restore;
    final productId = purchase.productId;
    if (productId == null) {
      if (purchase.provider != StorePaymentProvider.google ||
          _awaitingProductIds.isEmpty) {
        return null;
      }
      // Google returns the shared subscription without a base plan. Only an
      // explicit in-flight buy accepts it; the backend resolves the token.
      final intent = _awaitingProductIds.values.first;
      if (purchase.status != IapPurchaseStatus.pending) {
        _awaitingProductIds.clear();
      }
      return intent;
    }
    if (purchase.status == IapPurchaseStatus.pending) {
      return _awaitingProductIds[productId];
    }
    return _awaitingProductIds.remove(productId);
  }

  /// Finishes [purchase] natively. Only marks it completed on success so a
  /// failed finish call is retried the next time the Store redelivers it,
  /// instead of leaving it stuck unfinished forever.
  Future<void> _finishTransaction(IapPurchase purchase) async {
    try {
      await _iap.completePurchase(purchase);
      _completedPurchases.add(_purchaseKey(purchase));
    } catch (error, stackTrace) {
      appTalker.error('Failed to finish Store transaction', error, stackTrace);
    }
  }

  Future<void> _onRestoreRequested(
    PaywallRestoreRequested event,
    Emitter<PaywallState> emit,
  ) async {
    if (_awaitingProductIds.isNotEmpty ||
        _restoreInFlight ||
        _processingPurchases.isNotEmpty) {
      return;
    }
    _ensurePurchaseSubscription();
    // Held for the whole call, not consumed per-event like _awaitingProductIds:
    // a restore can resolve into several purchase updates, and on iOS they
    // arrive on the stream while this await is still pending.
    _restoreInFlight = true;
    emit(state.copyWith(purchaseStatus: AppBlocStatus.loading, error: null));
    try {
      final purchases = await _iap.restorePurchases();
      if (purchases.isEmpty && !isClosed) {
        emit(
          state.copyWith(
            purchaseStatus: AppBlocStatus.failure,
            error: const AppFailure(AppFailureReason.noPurchasesToRestore),
          ),
        );
      } else {
        // Populated before the loop (still inside `_restoreInFlight`'s
        // window) so the Android path — which `add()`s only after this
        // method's `finally` has already cleared that flag — is still
        // recognized as expected.
        _awaitingRestorePurchases.addAll(purchases.map(_purchaseKey));
        for (final purchase in purchases) {
          add(PaywallEvent.purchaseUpdated(purchase));
        }
      }
    } catch (error) {
      emit(
        state.copyWith(
          purchaseStatus: AppBlocStatus.failure,
          error: _storeFailure(error, AppFailureReason.purchaseFailed),
        ),
      );
    } finally {
      _restoreInFlight = false;
    }
  }

  static (StorePaymentProvider?, String) _purchaseKey(IapPurchase purchase) {
    final id = purchase.transactionId;
    return (
      purchase.provider,
      id != null && id.isNotEmpty
          ? 'transaction:$id'
          : 'proof:${purchase.productId}:${purchase.receiptData}',
    );
  }

  /// Sheet 1 #41 `iap_verify_fail`.
  ///
  /// The typed failure for something the Store (not the backend) refused.
  ///
  /// A repository call inside the same `try` has already been classified, so
  /// that verdict is kept; only a native IAP fault falls back to [fallback].
  static AppFailure _storeFailure(Object error, AppFailureReason fallback) =>
      error is AppFailure ? error : AppFailure(fallback);

  /// [productId] is null when the Store reported a product this build does not
  /// recognise; the failure still matters, so it is reported as `unknown`
  /// rather than dropped.
  void _reportVerifyFailure({
    required StoreProductId? productId,
    required AppFailureReason reason,
  }) {
    unawaited(
      _eventTracking.reportPurchaseVerifyFailed(
        productId: productId?.wireValue ?? 'unknown',
        reason: reason.name,
      ),
    );
  }

  /// The exact successful Store claim is the only attribution source.
  Future<void> _reportVerifiedConversion(
    PaymentStateSnapshotEntity snapshot,
    IapPurchase purchase,
    StorePaymentProvider provider,
    _PurchaseIntent intent,
  ) async {
    final environment = snapshot.verifiedPurchaseEnvironment;
    final eventId = snapshot.verifiedPurchaseEventId;
    final subscription = snapshot.subscription;
    if (environment == VerifiedPurchaseEnvironment.unknown ||
        eventId == null ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(eventId) ||
        subscription == null ||
        !subscription.hasVerifiedTrialState ||
        subscription.provider != provider ||
        subscription.status != StoreSubscriptionStatus.active ||
        (purchase.productId != null &&
            purchase.productId != subscription.currentProductId)) {
      return;
    }
    final productId = subscription.currentProductId;
    if (subscription.isTrial) {
      final trialId = subscription.trialStartEventId;
      final endsAt = subscription.trialEndsAt;
      if (intent != _PurchaseIntent.purchase ||
          trialId == null ||
          !RegExp(r'^[a-f0-9]{64}$').hasMatch(trialId) ||
          endsAt == null) {
        return;
      }
      await _eventTracking.reportTrialStarted(
        environment: environment,
        eventId: trialId,
        productId: productId.wireValue,
        trialEndsAt: endsAt,
      );
    } else if (environment == VerifiedPurchaseEnvironment.sandbox) {
      await _eventTracking.reportSandboxPurchase(
        eventId: eventId,
        productId: productId.wireValue,
      );
    } else {
      _reportRevenue(productId, purchase, environment, eventId);
      if (intent == _PurchaseIntent.purchase) {
        _reportAdPurchase(productId, environment, eventId);
      }
    }
  }

  /// Sheet 1 #37 `subscription_purchase`, as Firebase's revenue event.
  ///
  /// StoreKit 2 reports its verified transaction through Firebase's native IAP
  /// API instead of also sending `purchase`, which would double-count revenue.
  /// Other purchases require a valid Store price and currency.
  void _reportRevenue(
    StoreProductId productId,
    IapPurchase purchase,
    VerifiedPurchaseEnvironment environment,
    String eventId,
  ) {
    final transactionId = purchase.transactionId;
    if (purchase.provider == StorePaymentProvider.apple &&
        transactionId != null &&
        transactionId.isNotEmpty) {
      unawaited(
        _eventTracking.reportAppStorePurchaseVerified(
          transactionId,
          environment: environment,
          eventId: eventId,
        ),
      );
      return;
    }
    final product = state.products
        .where((candidate) => candidate.productId == productId)
        .firstOrNull;
    if (product == null ||
        product.currencyCode.isEmpty ||
        product.rawPrice <= 0) {
      return;
    }
    unawaited(
      _eventTracking.reportPurchaseVerified(
        environment: environment,
        eventId: eventId,
        productId: productId.wireValue,
        plan: PaymentPlan.pro.analyticsName,
        value: product.rawPrice,
        currency: product.currencyCode,
      ),
    );
  }

  void _reportAdPurchase(
    StoreProductId productId,
    VerifiedPurchaseEnvironment environment,
    String eventId,
  ) {
    final product = state.products
        .where((entry) => entry.productId == productId)
        .firstOrNull;
    final reporter = conversions;
    if (product == null || reporter == null) {
      return;
    }
    unawaited(
      reporter.purchase(
        environment: environment,
        eventId: eventId,
        productId: product.id,
        amount: product.rawPrice,
        currency: product.currencyCode,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _purchaseSubscription?.cancel();
    return super.close();
  }
}
