part of 'onboarding_bloc.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const factory OnboardingState({
    @Default(0) int currentPage,
    @Default('') String name,
    @Default(Gender.male) Gender gender,
    @Default(SexualOrientation.bisexual) SexualOrientation sexualOrientation,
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
  }) = _OnboardingState;
}
