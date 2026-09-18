part of 'interpretation_preferences_bloc.dart';

@freezed
sealed class InterpretationPreferencesEvent
    with _$InterpretationPreferencesEvent {
  //* Initial data event
  factory InterpretationPreferencesEvent.initial({
    ReadingVoiceEnum? readingVoice,
    ReadingLengthEnum? readingDepth,
  }) = InterpretationPreferencesInitial;

  const factory InterpretationPreferencesEvent.readingVoiceChanged(
    ReadingVoiceEnum value,
  ) = InterpretationPreferencesReadingVoiceChanged;

  const factory InterpretationPreferencesEvent.readingDepthChanged(
    ReadingLengthEnum value,
  ) = InterpretationPreferencesReadingDepthChanged;

  const factory InterpretationPreferencesEvent.onReadingVoiceSubmitted() =
      InterpretationPreferencesReadingVoiceSubmitted;

  const factory InterpretationPreferencesEvent.onReadingDepthSubmitted() =
      InterpretationPreferencesReadingDepthSubmitted;
}
