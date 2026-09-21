part of 'home_transit_bloc.dart';

@freezed
abstract class HomeTransitState with _$HomeTransitState {
  const factory HomeTransitState({
    /// The one round-trip this bloc owns: reading the transit feed.
    @Default(AppBlocStatus.initial) AppBlocStatus status,

    /// The event rows to render, already capped at what the overview shows.
    /// Empty while loading, on a failure, and on a legitimately empty feed —
    /// [status] is what distinguishes those.
    @Default(<TransitEvent>[]) List<TransitEvent> events,

    /// The aspect rows to render, capped independently of [events] so one
    /// busy kind cannot crowd the other out of the section.
    @Default(<TransitAspect>[]) List<TransitAspect> aspects,
  }) = _HomeTransitState;
}

extension HomeTransitStateX on HomeTransitState {
  /// Whether to render placeholder rows. Covers `initial` as well as
  /// `loading`: the first frame is built before the started event has emitted.
  /// A blank gap there would flash before the shimmer appeared.
  bool get isBusy =>
      status == AppBlocStatus.loading ||
      status == AppBlocStatus.refreshing;

  /// Whether the section has nothing to show and should be hidden entirely —
  /// an empty feed is a valid state (REQ-NEWS-001 `empty-state`), and a
  /// failed read is not worth an error banner on Home. Either kind of row is
  /// enough to keep the section, since they render under one heading.
  bool get isHidden => !isBusy && events.isEmpty && aspects.isEmpty;

  /// Whether the section has successfully loaded data at least once.
  bool get hasData =>
      status == AppBlocStatus.success &&
      (events.isNotEmpty || aspects.isNotEmpty);
}
