part of 'interpretation_preferences_bloc.dart';

@freezed
sealed class InterpretationPreferencesEvent
    with _$InterpretationPreferencesEvent {
  //* Initial data event
  factory InterpretationPreferencesEvent.initial({
    ReadingVoiceEnum? readingVoice,
    ReadingDepthEnum? readingDepth,
    AstrologyMode? astrologyMode,
  }) = InterpretationPreferencesInitial;

  const factory InterpretationPreferencesEvent.readingVoiceChanged(
    ReadingVoiceEnum value,
  ) = InterpretationPreferencesReadingVoiceChanged;

  const factory InterpretationPreferencesEvent.readingDepthChanged(
    ReadingDepthEnum value,
  ) = InterpretationPreferencesReadingDepthChanged;

  const factory InterpretationPreferencesEvent.onReadingVoiceSubmitted() =
      InterpretationPreferencesReadingVoiceSubmitted;

  const factory InterpretationPreferencesEvent.onReadingDepthSubmitted() =
      InterpretationPreferencesReadingDepthSubmitted;

  const factory InterpretationPreferencesEvent.changeAstrologyMode({
    required AstrologyMode mode,
  }) = InterpretationPreferencesAstrologyModeChanged;

  const factory InterpretationPreferencesEvent.onAstrologyModeSubmitted() =
      InterpretationPreferencesAstrologyModeSubmitted;
}
