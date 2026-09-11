// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthUserResponse _$AuthUserResponseFromJson(Map<String, dynamic> json) =>
    _AuthUserResponse(
      userId: json['user_id'] as String,
      isNewUser: json['is_new_user'] as bool,
      hasCompletedOnboarding: json['has_completed_onboarding'] as bool,
      language: json['language'] as String,
      name: json['name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      accessMode: json['access_mode'] as String?,
      gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
      sexualOrientation: $enumDecodeNullable(
        _$SexualOrientationEnumMap,
        json['sexual_orientation'],
      ),
      birthDate: json['birth_date'] == null
          ? null
          : DateTime.parse(json['birth_date'] as String),
      birthTimeKnowledge: $enumDecodeNullable(
        _$BirthTimeKnowledgeEnumMap,
        json['birth_time_knowledge'],
      ),
      birthHour: (json['birth_hour'] as num?)?.toInt(),
      birthMinute: (json['birth_minute'] as num?)?.toInt(),
      interests: (json['interests'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$OnboardingInterestEnumMap, e))
          .toList(),
      readingVoice: $enumDecodeNullable(
        _$OnboardingReadingVoiceEnumMap,
        json['reading_voice'],
      ),
      readingLength: $enumDecodeNullable(
        _$OnboardingReadingLengthEnumEnumMap,
        json['reading_length'],
      ),
      isPro: json['is_pro'] as bool? ?? false,
      consentAccepted: json['consent_accepted'] as bool? ?? false,
    );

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

const _$BirthTimeKnowledgeEnumMap = {
  BirthTimeKnowledge.known: 'known',
  BirthTimeKnowledge.unknown: 'unknown',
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
