import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/iap/i_iap_service.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/paywall/entities/plan_entity.dart';

part 'paywall_event.dart';
part 'paywall_state.dart';
part 'paywall_bloc.freezed.dart';

abstract final class PaywallErrorCode {
  static const purchaseFailed = 'purchase_failed';
  static const noPurchases = 'no_purchases';
}

/// Drives the Paywall screen: loads the mock store catalog, tracks the
/// selected plan, and runs the (mock) purchase/restore flow.
///
/// `@injectable` (factory), resolved via `sl<PaywallBloc>()` at the
/// route. TODO(replace-store-ids): once a real `IIapService` implementation
/// is wired in `iap_module.dart`, this bloc's shape (products/selection/
/// purchase/restore) stays the same — only the DI-provided service changes.
@injectable
class PaywallBloc extends Bloc<PaywallEvent, PaywallState> {
  PaywallBloc(this._iap) : super(const PaywallState()) {
    on<PaywallProductsRequested>(_onProductsRequested);
    on<PaywallPlanSelected>(_onPlanSelected);
    on<PaywallPurchaseRequested>(_onPurchaseRequested);
    on<PaywallPurchaseUpdated>(_onPurchaseUpdated);
    on<PaywallRestoreRequested>(_onRestoreRequested);
  }

  final IIapService _iap;
  StreamSubscription<IapPurchase>? _purchaseSubscription;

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
      emit(
        state.copyWith(
          loadProductsStatus: AppBlocStatus.initial,
          products: products,
          selectedProductId:
              state.selectedProductId ?? products.firstOrNull?.id,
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
    final product = state.products.where((p) => p.id == productId).firstOrNull;
    if (product == null) return;

    _ensurePurchaseSubscription();
    emit(state.copyWith(purchaseStatus: AppBlocStatus.loading, error: null));
    try {
      await _iap.buy(product);
    } catch (e) {
      emit(
        state.copyWith(
          purchaseStatus: AppBlocStatus.failure,
          error: ApiException.error(e),
        ),
      );
    }
  }

  void _onPurchaseUpdated(
    PaywallPurchaseUpdated event,
    Emitter<PaywallState> emit,
  ) {
    switch (event.purchase.status) {
      case IapPurchaseStatus.purchased:
      case IapPurchaseStatus.restored:
        // TODO(replace-api): verify event.purchase.receiptData against a
        // real backend payment endpoint once one exists.
        emit(
          state.copyWith(purchaseStatus: AppBlocStatus.success, error: null),
        );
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

  Future<void> _onRestoreRequested(
    PaywallRestoreRequested event,
    Emitter<PaywallState> emit,
  ) async {
    _ensurePurchaseSubscription();
    emit(state.copyWith(purchaseStatus: AppBlocStatus.loading, error: null));
    try {
      await _iap.restorePurchases();
      if (!isClosed && state.purchaseStatus == AppBlocStatus.loading) {
        emit(
          state.copyWith(
            purchaseStatus: AppBlocStatus.failure,
            error: ApiException.customError(
              code: PaywallErrorCode.noPurchases,
            ),
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          purchaseStatus: AppBlocStatus.failure,
          error: ApiException.error(e),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _purchaseSubscription?.cancel();
    return super.close();
  }
}
