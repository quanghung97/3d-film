part of 'paywall_bloc.dart';

/// Paywall state: the loaded Store products, the current selection, and the
/// authoritative backend result for the active purchase.
@freezed
abstract class PaywallState with _$PaywallState {
  const factory PaywallState({
    @Default(AppBlocStatus.initial) AppBlocStatus purchaseStatus,
    @Default(AppBlocStatus.initial) AppBlocStatus loadProductsStatus,
    @Default(<IapProduct>[]) List<IapProduct> products,
    StoreProductId? selectedProductId,
    ApiException? error,
    PaymentStateSnapshotEntity? paymentState,
  }) = _PaywallState;
}

extension PaywallStateX on PaywallState {
  bool get isLoadingProducts => loadProductsStatus == AppBlocStatus.loading;
  bool get isPurchasing => purchaseStatus == AppBlocStatus.loading;

  StoreProductId get selectedPlanType =>
      selectedProductId == null ? StoreProductId.monthly : selectedProductId!;
}
