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
