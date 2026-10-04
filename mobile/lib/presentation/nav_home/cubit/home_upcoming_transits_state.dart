part of 'home_upcoming_transits_cubit.dart';

/// What the Home orbit shows for the user's upcoming transits.
@freezed
sealed class HomeUpcomingTransitsState with _$HomeUpcomingTransitsState {
  /// Nothing to show yet: the cache has not been read. Brief, and drawn as
  /// an empty orbit area so a cached list appears without a skeleton first.
  const factory HomeUpcomingTransitsState.initial() =
      HomeUpcomingTransitsInitial;

  /// Waiting for the first answer, with nothing cached to show meanwhile.
  const factory HomeUpcomingTransitsState.loading() =
      HomeUpcomingTransitsLoading;

  /// The transits to put on the orbit, soonest first; never empty.
  const factory HomeUpcomingTransitsState.success(List<TransitEvent> transits) =
      HomeUpcomingTransitsSuccess;

  /// The next three months legitimately hold no transits to show.
  const factory HomeUpcomingTransitsState.empty() = HomeUpcomingTransitsEmpty;

  /// The read failed; the orbit offers a retry.
  const factory HomeUpcomingTransitsState.failure() =
      HomeUpcomingTransitsFailure;
}
