part of 'onboarding_bloc.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(0) int currentPage,
    @Default('') String name,
    @Default(Gender.male) Gender gender,
    @Default(SexualOrientation.heterosexuality)
    SexualOrientation sexualOrientation,
    @Default(false) bool profileDefaultsInitialized,
    DateTime? birthDate,
    BirthPlaceEntity? birthPlace,
    @Default(BirthTimeKnowledge.known) BirthTimeKnowledge birthTimeKnowledge,
    TimeOfDay? birthTime,
    @Default(AppTimePickerPeriod.am) AppTimePickerPeriod birthTimePeriod,
    @Default(<OnboardingInterest>[
      OnboardingInterest.spirituality,
      OnboardingInterest.fengShuiLifestyle,
    ])
    List<OnboardingInterest> interests,
    @Default(OnboardingReadingVoice.digitalSoulmate)
    OnboardingReadingVoice readingVoice,
  }) = _OnboardingState;

}

extension OnboardingStateContinue on OnboardingState {
  /// Whether the active onboarding page has all data required to continue.
  bool get canContinue => switch (currentPage) {
    0 =>
      name.trim().isNotEmpty &&
          gender.name.isNotEmpty &&
          sexualOrientation.name.isNotEmpty,
    1 => birthDate != null,
    2 => birthPlace != null,
    3 => true,
    4 => birthTimeKnowledge == BirthTimeKnowledge.unknown || birthTime != null,
    5 => interests.isNotEmpty,
    6 => true,
    _ => false,
  };
}
