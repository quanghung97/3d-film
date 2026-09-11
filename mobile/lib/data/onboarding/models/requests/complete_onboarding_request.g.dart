// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'complete_onboarding_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$CompleteOnboardingRequestToJson(
  _CompleteOnboardingRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'gender': _$GenderEnumMap[instance.gender]!,
  'sexual_orientation': _$SexualOrientationEnumMap[instance.sexualOrientation]!,
  'selected_interest': _$OnboardingInterestEnumMap[instance.selectedInterest]!,
  'birth_time_known': instance.birthTimeKnown,
  'birth_date': instance.birthDate,
  'birth_city': instance.birthCity,
  'timezone': instance.timezone,
  'tos_accepted': instance.tosAccepted,
  'finance_disclaimer_shown': instance.financeDisclaimerShown,
  'preferred_interpretation_style':
      _$OnboardingReadingVoiceEnumMap[instance.preferredInterpretationStyle],
  'preferred_interpretation_length':
      _$OnboardingReadingLengthEnumEnumMap[instance
          .preferredInterpretationLength],
  'birth_time': instance.birthTime,
  'birth_latitude': instance.birthLatitude,
  'birth_longitude': instance.birthLongitude,
};

const _$GenderEnumMap = {
  Gender.male: 'male',
  Gender.female: 'female',
  Gender.preferNotToSay: 'prefer_not_to_say',
};

const _$SexualOrientationEnumMap = {
  SexualOrientation.heterosexuality: 'heterosexuality',
  SexualOrientation.homosexuality: 'homosexuality',
  SexualOrientation.bisexuality: 'bisexuality',
  SexualOrientation.asexuality: 'asexuality',
  SexualOrientation.preferNotToSay: 'prefer_not_to_say',
};

const _$OnboardingInterestEnumMap = {
  OnboardingInterest.health: 'health',
  OnboardingInterest.career: 'career',
  OnboardingInterest.finance: 'finance',
  OnboardingInterest.spirituality: 'spiritual',
  OnboardingInterest.lovePartnership: 'love',
  OnboardingInterest.family: 'spiritual',
  OnboardingInterest.fengShuiLifestyle: 'spiritual',
};

const _$OnboardingReadingVoiceEnumMap = {
  OnboardingReadingVoice.digitalSoulmate: 'digital_soulmate',
  OnboardingReadingVoice.warmFriend: 'warm_friend',
  OnboardingReadingVoice.practicalCoach: 'practical_coach',
  OnboardingReadingVoice.classicJyotishi: 'classic_jyotishi',
  OnboardingReadingVoice.poeticStoryteller: 'poetic_storyteller',
  OnboardingReadingVoice.beginnerFriendly: 'beginner_friendly',
};

const _$OnboardingReadingLengthEnumEnumMap = {
  OnboardingReadingLengthEnum.brief: 'brief',
  OnboardingReadingLengthEnum.balanced: 'balanced',
  OnboardingReadingLengthEnum.deep: 'deep',
};
