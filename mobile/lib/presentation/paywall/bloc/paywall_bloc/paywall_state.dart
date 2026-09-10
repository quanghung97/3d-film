part of 'paywall_bloc.dart';

/// Paywall state: the loaded (mock) store products, the current
/// selection, and the async phase via the shared [AppBlocStatus].
@freezed
abstract class PaywallState with _$PaywallState {
  const factory PaywallState({
    @Default(AppBlocStatus.initial) AppBlocStatus purchaseStatus,
    @Default(AppBlocStatus.initial) AppBlocStatus loadProductsStatus,
    @Default(<IapProduct>[]) List<IapProduct> products,
    String? selectedProductId,
    ApiException? error,
  }) = _PaywallState;
}

extension PaywallStateX on PaywallState {
  bool get isLoadingProducts => loadProductsStatus == AppBlocStatus.loading;
  bool get isPurchasing => purchaseStatus == AppBlocStatus.loading;

  PlanType get selectedPlanType => selectedProductId == null
      ? PlanType.monthly
      : PlanType.fromStoreId(selectedProductId!) ?? PlanType.monthly;
}
