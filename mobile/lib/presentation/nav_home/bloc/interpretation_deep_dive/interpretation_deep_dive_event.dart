part of 'interpretation_deep_dive_bloc.dart';

@freezed
sealed class InterpretationDeepDiveEvent with _$InterpretationDeepDiveEvent {
  /// Loads the selected domain the first time Home needs it.
  const factory InterpretationDeepDiveEvent.started({
    required InterpretationDomain domain,
  }) = InterpretationDeepDiveStarted;

  /// Reloads the selected domain after an explicit Home refresh.
  const factory InterpretationDeepDiveEvent.refreshed({
    required InterpretationDomain domain,
  }) = InterpretationDeepDiveRefreshed;

  const factory InterpretationDeepDiveEvent.domainChanged({
    required InterpretationDomain domain,
  }) = InterpretationDeepDiveDomainChanged;
}
