part of 'home_transit_bloc.dart';

@freezed
sealed class HomeTransitEvent with _$HomeTransitEvent {
  /// Loads the transit feed when the Home flow is created.
  const factory HomeTransitEvent.started(AstrologyMode mode) =
      HomeTransitStarted;

  /// Reloads the transit feed after a pull-to-refresh gesture.
  const factory HomeTransitEvent.refreshed(AstrologyMode mode) =
      HomeTransitRefreshed;
}
