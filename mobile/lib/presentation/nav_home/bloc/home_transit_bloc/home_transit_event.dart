part of 'home_transit_bloc.dart';

@freezed
sealed class HomeTransitEvent with _$HomeTransitEvent {
  /// Loads the transit feed when the Home flow is created.
  const factory HomeTransitEvent.started(AstrologyMode mode) =
      HomeTransitStarted;

  /// Reloads the transit feed after pull-to-refresh or an empty/failure retry.
  const factory HomeTransitEvent.refreshed(AstrologyMode mode) =
      HomeTransitRefreshed;
}
