part of 'onboarding_bloc.dart';

@freezed
sealed class OnboardingEvent with _$OnboardingEvent {
  const factory OnboardingEvent.initialized({UserEntity? user}) =
      OnboardingInitialized;

  /// Fired as the `PageView` settles, carrying the newly accessed page index.
  /// The BLoC hydrates page-owned defaults while preserving existing selections.
  const factory OnboardingEvent.pageChanged(int index) = OnboardingPageChanged;

  const factory OnboardingEvent.nameChanged(String name) =
      OnboardingNameChanged;

  const factory OnboardingEvent.genderChanged(Gender? gender) =
      OnboardingGenderChanged;

  const factory OnboardingEvent.orientationChanged(
    SexualOrientation? orientation,
  ) = OnboardingOrientationChanged;

  const factory OnboardingEvent.profileDefaultsInitialized() =
      OnboardingProfileDefaultsInitialized;

  const factory OnboardingEvent.birthDateChanged(DateTime birthDate) =
      OnboardingBirthDateChanged;

  const factory OnboardingEvent.birthPlaceChanged(BirthPlaceEntity birthPlace) =
      OnboardingBirthPlaceChanged;

  const factory OnboardingEvent.birthTimeKnowledgeChanged(
    BirthTimeKnowledge knowledge,
  ) = OnboardingBirthTimeKnowledgeChanged;

  const factory OnboardingEvent.birthTimeChanged(TimeOfDay birthTime) =
      OnboardingBirthTimeChanged;

  const factory OnboardingEvent.birthTimePeriodChanged(
    AppTimePickerPeriod period,
  ) = OnboardingBirthTimePeriodChanged;

  const factory OnboardingEvent.interestToggled({
    OnboardingInterest? interest,
    List<OnboardingInterest>? interests,
  }) = OnboardingInterestToggled;

  const factory OnboardingEvent.readingVoiceChanged(
    OnboardingReadingVoice voice,
  ) = OnboardingReadingVoiceChanged;

  const factory OnboardingEvent.readingLengthChanged(
    OnboardingReadingLengthEnum length,
  ) = OnboardingReadingLengthChanged;

  const factory OnboardingEvent.proStatusChanged(bool isPro) =
      OnboardingProStatusChanged;

  const factory OnboardingEvent.consentChanged(bool accepted) =
      OnboardingConsentChanged;

  /// Persists the checkpoint represented by the active physical page.
  const factory OnboardingEvent.continueRequested() =
      OnboardingContinueRequested;
}
