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
        _$ReadingVoiceEnumEnumMap,
        json['preferred_interpretation_style'],
      ),
      preferredInterpretationLength: $enumDecode(
        _$ReadingLengthEnumEnumMap,
        json['preferred_interpretation_length'],
      ),
      ahaConsumed: json['aha_consumed'] as bool,
    );

const _$PaymentPlanEnumMap = {PaymentPlan.free: 'free', PaymentPlan.pro: 'pro'};

const _$ReadingVoiceEnumEnumMap = {
  ReadingVoiceEnum.digitalSoulmate: 'digital_soulmate',
  ReadingVoiceEnum.warmFriend: 'warm_friend',
  ReadingVoiceEnum.practicalCoach: 'practical_coach',
  ReadingVoiceEnum.classicJyotishi: 'classic_jyotishi',
  ReadingVoiceEnum.poeticStoryteller: 'poetic_storyteller',
  ReadingVoiceEnum.beginnerFriendly: 'beginner_friendly',
};

const _$ReadingLengthEnumEnumMap = {
  ReadingLengthEnum.brief: 'brief',
  ReadingLengthEnum.balanced: 'balanced',
  ReadingLengthEnum.deep: 'deep',
};
