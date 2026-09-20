import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';

part 'paywall_event.dart';
part 'paywall_state.dart';
part 'paywall_bloc.freezed.dart';

abstract final class PaywallErrorCode {
  static const purchaseFailed = 'purchase_failed';
  static const noPurchases = 'no_purchases';
  static const catalogUnavailable = 'catalog_unavailable';
  static const notEntitled = 'not_entitled';
}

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
  PaywallBloc(this._iap, this._paymentRepository)
    : super(const PaywallState()) {
    on<PaywallProductsRequested>(_onProductsRequested);
    on<PaywallPlanSelected>(_onPlanSelected);
    on<PaywallPurchaseRequested>(_onPurchaseRequested);
    on<PaywallPurchaseUpdated>(_onPurchaseUpdated);
    on<PaywallRestoreRequested>(_onRestoreRequested);
  }

  final IIapService _iap;
  final IPaymentRepository _paymentRepository;
  StreamSubscription<IapPurchase>? _purchaseSubscription;
  final _processingPurchases = <IapPurchase>{};
  final _completedPurchases = <IapPurchase>{};

  /// Product IDs a user-initiated `buy()`/`changeSubscription()` is waiting
  /// on. Consumed (removed) by the matching terminal purchase update.
  final _awaitingProductIds = <StoreProductId>{};

  /// True for the duration of an explicit restore request — covers the iOS
  /// path, where restored purchases arrive on `purchaseUpdates` *while*
  /// `restorePurchases()` is still awaiting.
  bool _restoreInFlight = false;

  /// The exact purchases a completed restore call returned — covers the
  /// Android path, where they are `add()`-ed only *after* `restorePurchases()`
  /// resolves (i.e. after [_restoreInFlight] has already been reset).
  final _awaitingRestorePurchases = <IapPurchase>{};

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
        throw ApiException.customError(
          code: PaywallErrorCode.catalogUnavailable,
        );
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
    } catch (e) {
      emit(
        state.copyWith(
          loadProductsStatus: AppBlocStatus.failure,
          error: ApiException.error(e),
        ),
      );
    }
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
    final productId = state.selectedProductId;
    if (productId == null) return;
    final product = state.products
        .where((p) => p.productId == productId)
        .firstOrNull;
    if (product == null) return;

    _ensurePurchaseSubscription();
    _awaitingProductIds.add(productId);
    emit(state.copyWith(purchaseStatus: AppBlocStatus.loading, error: null));
    try {
      final currentProductId =
          state.paymentState?.subscription?.currentProductId;
      if (currentProductId != null && currentProductId != productId) {
        await _iap.changeSubscription(product);
        emit(
          state.copyWith(purchaseStatus: AppBlocStatus.initial, error: null),
        );
        return;
      }
      await _iap.buy(product);
    } catch (e) {
      // The native call itself failed synchronously — no purchase update will
      // ever arrive for it, so nothing will consume this entry.
      _awaitingProductIds.remove(productId);
      emit(
        state.copyWith(
          purchaseStatus: AppBlocStatus.failure,
          error: ApiException.error(e),
        ),
      );
    }
  }

  Future<void> _onPurchaseUpdated(
    PaywallPurchaseUpdated event,
    Emitter<PaywallState> emit,
  ) async {
    if (_processingPurchases.contains(event.purchase) ||
        _completedPurchases.contains(event.purchase)) {
      return;
    }

    if (!_isExpectedPurchase(event.purchase)) {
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

    switch (event.purchase.status) {
      case IapPurchaseStatus.purchased:
      case IapPurchaseStatus.restored:
        final provider = event.purchase.provider;
        final productId = event.purchase.productId;
        if (provider == null ||
            productId == null ||
            event.purchase.receiptData.trim().isEmpty) {
          await _finishTransaction(event.purchase);
          emit(
            state.copyWith(
              purchaseStatus: AppBlocStatus.failure,
              error: ApiException.customError(
                code: PaywallErrorCode.purchaseFailed,
              ),
            ),
          );
          return;
        }
        _processingPurchases.add(event.purchase);
        emit(
          state.copyWith(purchaseStatus: AppBlocStatus.loading, error: null),
        );
        try {
          final snapshot = event.purchase.status == IapPurchaseStatus.restored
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
            emit(
              state.copyWith(
                purchaseStatus: AppBlocStatus.failure,
                error: ApiException.customError(
                  code: PaywallErrorCode.notEntitled,
                ),
                paymentState: snapshot,
              ),
            );
            return;
          }
          emit(
            state.copyWith(
              purchaseStatus: AppBlocStatus.success,
              error: null,
              paymentState: snapshot,
            ),
          );
        } catch (error, stackTrace) {
          await _finishTransaction(event.purchase);
          emit(
            state.copyWith(
              purchaseStatus: AppBlocStatus.failure,
              error: ApiException.error(error, stackTrace),
            ),
          );
        } finally {
          _processingPurchases.remove(event.purchase);
        }
      case IapPurchaseStatus.error:
        emit(
          state.copyWith(
            purchaseStatus: AppBlocStatus.failure,
            error: ApiException.customError(
              code: PaywallErrorCode.purchaseFailed,
            ),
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
  bool _isExpectedPurchase(IapPurchase purchase) {
    if (_awaitingRestorePurchases.remove(purchase)) return true;
    if (_restoreInFlight) return true;
    final productId = purchase.productId;
    return productId != null && _awaitingProductIds.remove(productId);
  }

  /// Finishes [purchase] natively. Only marks it completed on success so a
  /// failed finish call is retried the next time the Store redelivers it,
  /// instead of leaving it stuck unfinished forever.
  Future<void> _finishTransaction(IapPurchase purchase) async {
    try {
      await _iap.completePurchase(purchase);
      _completedPurchases.add(purchase);
    } catch (error, stackTrace) {
      appTalker.error('Failed to finish Store transaction', error, stackTrace);
    }
  }

  Future<void> _onRestoreRequested(
    PaywallRestoreRequested event,
    Emitter<PaywallState> emit,
  ) async {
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
            error: ApiException.customError(code: PaywallErrorCode.noPurchases),
          ),
        );
      } else {
        // Populated before the loop (still inside `_restoreInFlight`'s
        // window) so the Android path — which `add()`s only after this
        // method's `finally` has already cleared that flag — is still
        // recognized as expected.
        _awaitingRestorePurchases.addAll(purchases);
        for (final purchase in purchases) {
          add(PaywallEvent.purchaseUpdated(purchase));
        }
      }
    } catch (e) {
      emit(
        state.copyWith(
          purchaseStatus: AppBlocStatus.failure,
          error: ApiException.error(e),
        ),
      );
    } finally {
      _restoreInFlight = false;
    }
  }

  @override
  Future<void> close() async {
    await _purchaseSubscription?.cancel();
    return super.close();
  }
}
