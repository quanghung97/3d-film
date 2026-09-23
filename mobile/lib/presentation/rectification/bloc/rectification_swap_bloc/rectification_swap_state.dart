part of 'rectification_swap_bloc.dart';

@freezed
abstract class RectificationSwapState with _$RectificationSwapState {
  const factory RectificationSwapState({
    /// First-load phase: loading the applied session recommendation.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// The applied session facts and candidates returned by the recommendation
    /// endpoint; `null` until [status] is [AppBlocStatus.success].
    RectificationRecommendation? recommendation,

    /// The deck's locally selected proposal id until
    /// [RectificationSwapEvent.applyRequested] commits it.
    String? selectedTimeId,

    /// The `Áp dụng phương án mới` round-trip phase, independent of
    /// [status] so an apply failure never re-triggers the first-load
    /// loading UI.
    @Default(AppBlocStatus.initial) AppBlocStatus applyStatus,
    ApiException? error,
  }) = _RectificationSwapState;
}

extension RectificationSwapStateX on RectificationSwapState {
  bool get isLoading => status == AppBlocStatus.loading;
  bool get isApplying => applyStatus == AppBlocStatus.loading;
  List<ProposedTime> get proposedTimes =>
      recommendation?.proposedTimes ?? const [];
}
