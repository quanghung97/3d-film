part of 'home_upcoming_transits_cubit.dart';

/// What the Home orbit shows for the user's upcoming transits.
@freezed
sealed class HomeUpcomingTransitsState with _$HomeUpcomingTransitsState {
  /// Waiting for the first answer, or for a reload.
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
