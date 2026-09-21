part of 'home_transit_cubit.dart';

@freezed
abstract class HomeTransitState with _$HomeTransitState {
  const factory HomeTransitState({
    /// The one round-trip this cubit owns: reading the transit feed.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// The rows to render, already capped at what the overview shows.
    /// Empty while loading, on a failure, and on a legitimately empty feed —
    /// [status] is what distinguishes those.
    @Default(<TransitEvent>[]) List<TransitEvent> events,
  }) = _HomeTransitState;
}

extension HomeTransitStateX on HomeTransitState {
  /// Whether to render placeholder rows. Covers `initial` as well as
  /// `loading`: the first frame is built before `load()` has emitted, and a
  /// blank gap there would flash before the shimmer appeared.
  bool get isBusy =>
      status == AppBlocStatus.initial || status == AppBlocStatus.loading;

  /// Whether the section has nothing to show and should be hidden entirely —
  /// an empty feed is a valid state (REQ-NEWS-001 `empty-state`), and a
  /// failed read is not worth an error banner on Home.
  bool get isHidden => !isBusy && events.isEmpty;
}
