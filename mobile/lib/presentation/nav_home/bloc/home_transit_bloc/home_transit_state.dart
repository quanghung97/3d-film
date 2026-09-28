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
  /// Whether the feed has an in-flight operation, including pull-to-refresh.
  bool get isBusy =>
      status == AppBlocStatus.initial ||
      status == AppBlocStatus.loading ||
      status == AppBlocStatus.refreshing;

  /// Show placeholders only when there is no settled feed to keep visible.
  bool get isLoading =>
      status == AppBlocStatus.initial || status == AppBlocStatus.loading;

  /// Whether the section has successfully loaded data at least once.
  bool get hasData => events.isNotEmpty || aspects.isNotEmpty;
}
