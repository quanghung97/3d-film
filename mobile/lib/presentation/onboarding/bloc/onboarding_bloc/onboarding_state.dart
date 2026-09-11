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
    @Default(OnboardingReadingLengthEnum.brief)
    OnboardingReadingLengthEnum readingLength,
    @Default(false) bool isPro,
    @Default(false) bool consentAccepted,
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    ApiException? error,
  }) = _OnboardingState;
}

extension OnboardingStateContinue on OnboardingState {
  /// Whether the active onboarding page has all data required to continue.
  bool get canContinue =>
      switch (AppConstants.onboardingPhysicalPageForIndex(currentPage)) {
        AppConstants.onboardingProfilePhysicalPage =>
          name.trim().isNotEmpty &&
              gender.name.isNotEmpty &&
              sexualOrientation.name.isNotEmpty,
        AppConstants.onboardingBirthDatePhysicalPage => birthDate != null,
        AppConstants.onboardingAddressPhysicalPage => birthPlace != null,
        AppConstants.onboardingBirthTimePhysicalPage => true,
        AppConstants.onboardingBirthTimePickerPhysicalPage =>
          birthTimeKnowledge == BirthTimeKnowledge.unknown || birthTime != null,
        AppConstants.onboardingInterestsPhysicalPage => interests.isNotEmpty,
        AppConstants.onboardingReadingVoicePhysicalPage => true,
        AppConstants.onboardingReadingLengthPhysicalPage => true,
        AppConstants.onboardingConsentPhysicalPage => consentAccepted,
        _ => false,
      };
}
