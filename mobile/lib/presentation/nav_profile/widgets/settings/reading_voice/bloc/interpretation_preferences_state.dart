part of 'interpretation_preferences_bloc.dart';

@freezed
abstract class InterpretationPreferencesState
    with _$InterpretationPreferencesState {
  const factory InterpretationPreferencesState({
    @Default(ReadingVoiceEnum.beginnerFriendly) ReadingVoiceEnum readingVoice,
    @Default(ReadingLengthEnum.balanced) ReadingLengthEnum readingDepth,

    @Default(AppBlocStatus.initial) AppBlocStatus status,

    ApiException? error,

    UserEntity? user,
  }) = _InterpretationPreferencesState;
}
