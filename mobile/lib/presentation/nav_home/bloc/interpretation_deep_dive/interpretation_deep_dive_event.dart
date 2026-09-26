part of 'interpretation_deep_dive_bloc.dart';

@freezed
sealed class InterpretationDeepDiveEvent with _$InterpretationDeepDiveEvent {
  /// Loads the selected domain the first time Home needs it.
  const factory InterpretationDeepDiveEvent.started({
    required UserEntity user,
    @Default(false) bool isRetry,
  }) = InterpretationDeepDiveStarted;

  /// Reloads the selected domain after an explicit Home refresh.
  const factory InterpretationDeepDiveEvent.refreshed({
    required UserEntity user,
  }) = InterpretationDeepDiveRefreshed;

  /// Applies one validated interpretation SSE event.
  const factory InterpretationDeepDiveEvent.streamEventReceived({
    required int requestVersion,
    required InterpretationStreamEvent event,
  }) = InterpretationDeepDiveStreamEventReceived;

  const factory InterpretationDeepDiveEvent.streamFailed({
    required int requestVersion,
    required Object error,
  }) = InterpretationDeepDiveStreamFailed;
}
