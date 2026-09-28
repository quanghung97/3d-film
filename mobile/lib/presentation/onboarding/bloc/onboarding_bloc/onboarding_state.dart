part of 'onboarding_bloc.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(0) int currentPage,
    @Default('') String name,
    Gender? gender,
    SexualOrientation? sexualOrientation,
    DateTime? birthDate,
    BirthPlaceEntity? birthPlace,
    String? birthCity,
    String? birthTimezone,
    double? birthLatitude,
    double? birthLongitude,
    @Default(BirthTimeKnowledge.known) BirthTimeKnowledge birthTimeKnowledge,
    TimeOfDay? birthTime,
    @Default(AppTimePickerPeriod.am) AppTimePickerPeriod birthTimePeriod,
    @Default(false) bool skipBirthTimePicker,
    @Default(<InterpretationDomain>[InterpretationDomain.spiritual])
    List<InterpretationDomain> interests,
    @Default(ReadingVoiceEnum.digitalSoulmate)
    ReadingVoiceEnum readingVoice,
    @Default(ReadingDepthEnum.brief)
    ReadingDepthEnum readingLength,
    @Default(false) bool isPro,
    @Default(false) bool consentAccepted,
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    OnboardingCheckpoint? submittingCheckpoint,
    OnboardingSubmitResult? submitResult,
    AppFailure? error,
  }) = _OnboardingState;
}

extension OnboardingStateContinue on OnboardingState {
  bool get isSubmitting => submittingCheckpoint != null;

  bool get hasFinalSessionResult =>
      submitResult is OnboardingSubmitFinalSession;

  /// Whether the active onboarding page has all data required to continue.
  bool get canContinue {
    if (hasFinalSessionResult) return false;

    return switch (AppConstants.onboardingPhysicalPageForIndex(currentPage)) {
      AppConstants.onboardingProfilePhysicalPage =>
        name.trim().isNotEmpty &&
            gender != null &&
            sexualOrientation != null,
      AppConstants.onboardingBirthDatePhysicalPage => birthDate != null,
      AppConstants.onboardingAddressPhysicalPage =>
        birthCity?.trim().isNotEmpty == true &&
            birthTimezone?.isNotEmpty == true &&
            ((birthLatitude == null && birthLongitude == null) ||
                (birthLatitude != null && birthLongitude != null)),
      AppConstants.onboardingBirthTimePhysicalPage => true,
      AppConstants.onboardingBirthTimePickerPhysicalPage =>
        birthTimeKnowledge == BirthTimeKnowledge.unknown ||
            (birthTimeKnowledge == BirthTimeKnowledge.known &&
                birthTime != null),
      AppConstants.onboardingInterestsPhysicalPage => interests.length == 1,
      AppConstants.onboardingReadingVoicePhysicalPage => interests.length == 1,
      AppConstants.onboardingReadingLengthPhysicalPage => true,
      AppConstants.onboardingConsentPhysicalPage => consentAccepted,
      _ => false,
    };
  }
}
