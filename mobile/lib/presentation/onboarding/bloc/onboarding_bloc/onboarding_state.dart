part of 'onboarding_bloc.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(0) int currentPage,
    @Default('') String name,
    @Default(Gender.male) Gender gender,
    @Default(SexualOrientation.bisexual) SexualOrientation sexualOrientation,
  }) = _OnboardingState;
}
