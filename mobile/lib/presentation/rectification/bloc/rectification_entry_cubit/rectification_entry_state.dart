part of 'rectification_entry_cubit.dart';

@freezed
abstract class RectificationEntryState with _$RectificationEntryState {
  const factory RectificationEntryState({
    /// The one round-trip this cubit owns: resolving where a tap leads.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// The resolved facts, once [status] is success. `destinationHandled`
    /// drops [status] back to initial but keeps these, so a refusal already
    /// paid for can answer the next tap; `cacheInvalidated` drops them.
    RectificationRecommendation? recommendation,
    ApiException? error,
  }) = _RectificationEntryState;
}

extension RectificationEntryStateX on RectificationEntryState {
  bool get isResolving => status == AppBlocStatus.loading;

  /// Where to go, or `null` while nothing has resolved yet. Reading it
  /// through the recommendation keeps the routing rule in one place
  /// (the domain), not duplicated per entry point.
  RectificationEntryTarget? get target =>
      status == AppBlocStatus.success ? recommendation?.entryTarget : null;
}
