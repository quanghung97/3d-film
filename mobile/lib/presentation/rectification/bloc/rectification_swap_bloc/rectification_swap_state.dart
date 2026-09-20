part of 'rectification_swap_bloc.dart';

@freezed
abstract class RectificationSwapState with _$RectificationSwapState {
  const factory RectificationSwapState({
    /// Set by the route's path parameter at mount.
    required String sessionId,

    /// First-load phase: loading the applied session.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// The loaded session; `null` until [status] is
    /// [AppBlocStatus.success].
    RectificationSession? session,

    /// The deck's locally selected proposal id, independent of [session]
    /// .selectedTimeId until [RectificationSwapEvent.applyRequested]
    /// commits it.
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
  List<ProposedTime> get proposedTimes => session?.proposedTimes ?? const [];
}
