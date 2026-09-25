part of 'interpretation_deep_dive_bloc.dart';

@freezed
sealed class InterpretationDeepDiveEvent with _$InterpretationDeepDiveEvent {
  /// Loads the selected domain the first time Home needs it.
  const factory InterpretationDeepDiveEvent.started({
    required InterpretationDomain domain,
    required UserEntity user,
  }) = InterpretationDeepDiveStarted;

  /// Reloads the selected domain after an explicit Home refresh.
  const factory InterpretationDeepDiveEvent.refreshed({
    required InterpretationDomain domain,
    required UserEntity user,
  }) = InterpretationDeepDiveRefreshed;

  const factory InterpretationDeepDiveEvent.domainChanged({
    required InterpretationDomain domain,
    required UserEntity user,
  }) = InterpretationDeepDiveDomainChanged;

  /// Applies one validated interpretation SSE event.
  const factory InterpretationDeepDiveEvent.streamEventReceived({
    required InterpretationDomain domain,
    required InterpretationStreamEvent event,
  }) = InterpretationDeepDiveStreamEventReceived;

  /// Reports an interpretation stream transport/parser failure.
  const factory InterpretationDeepDiveEvent.streamFailed({
    required InterpretationDomain domain,
    required Object error,
  }) = InterpretationDeepDiveStreamFailed;
}
