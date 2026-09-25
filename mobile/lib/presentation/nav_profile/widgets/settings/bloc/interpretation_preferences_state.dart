part of 'interpretation_preferences_bloc.dart';

@freezed
abstract class InterpretationPreferencesState
    with _$InterpretationPreferencesState {
  const factory InterpretationPreferencesState({
    @Default(ReadingVoiceEnum.beginnerFriendly) ReadingVoiceEnum readingVoice,
    @Default(ReadingDepthEnum.balanced) ReadingDepthEnum readingDepth,
    @Default(AstrologyMode.western) AstrologyMode astrologyMode,

    @Default(AppBlocStatus.initial) AppBlocStatus status,

    ApiException? error,

    UserEntity? user,
  }) = _InterpretationPreferencesState;
}
