// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entitlement_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EntitlementResponse _$EntitlementResponseFromJson(Map<String, dynamic> json) =>
    _EntitlementResponse(
      plan: $enumDecode(
        _$PaymentPlanEnumMap,
        json['plan'],
        unknownValue: PaymentPlan.free,
      ),
      preferredInterpretationStyle: $enumDecode(
        _$OnboardingReadingVoiceEnumMap,
        json['preferred_interpretation_style'],
      ),
      preferredInterpretationLength: $enumDecode(
        _$OnboardingReadingLengthEnumEnumMap,
        json['preferred_interpretation_length'],
      ),
      ahaConsumed: json['aha_consumed'] as bool,
    );

const _$PaymentPlanEnumMap = {PaymentPlan.free: 'free', PaymentPlan.pro: 'pro'};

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
