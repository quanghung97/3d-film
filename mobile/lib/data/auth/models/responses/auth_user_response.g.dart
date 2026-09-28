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
      email: json['email'] as String?,
      name: json['name'] as String?,
      nameSource: $enumDecodeNullable(
        _$UserNameSourceEnumMap,
        json['name_source'],
      ),
      avatarUrl: json['avatar_url'] as String?,
      accessMode: $enumDecodeNullable(_$AccessModeEnumMap, json['access_mode']),
      gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
      sexualOrientation: $enumDecodeNullable(
        _$SexualOrientationEnumMap,
        json['sexual_orientation'],
      ),
      birthDate: json['birth_date'] == null
          ? null
          : DateTime.parse(json['birth_date'] as String),
      birthCity: json['birth_city'] as String?,
      birthTimezone: json['birth_timezone'] as String?,
      birthLatitude: (json['birth_latitude'] as num?)?.toDouble(),
      birthLongitude: (json['birth_longitude'] as num?)?.toDouble(),
      birthTimeKnowledge: $enumDecodeNullable(
        _$BirthTimeKnowledgeEnumMap,
        json['birth_time_knowledge'],
      ),
      birthHour: (json['birth_hour'] as num?)?.toInt(),
      birthMinute: (json['birth_minute'] as num?)?.toInt(),
      interests: (json['interests'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$InterpretationDomainEnumMap, e))
          .toList(),
      readingVoice: $enumDecodeNullable(
        _$ReadingVoiceEnumEnumMap,
        json['reading_voice'],
      ),
      readingLength: $enumDecodeNullable(
        _$ReadingDepthEnumEnumMap,
        json['reading_length'],
      ),
      isPro: json['is_pro'] as bool? ?? false,
      hasJournalPin: json['has_journal_pin'] as bool?,
      journalAiOptin: json['journal_ai_optin'] as bool? ?? false,
      consentAccepted: json['consent_accepted'] as bool? ?? false,
      profileSubmittedAt: json['profile_submitted_at'] == null
          ? null
          : DateTime.parse(json['profile_submitted_at'] as String),
      lastSubmittedCheckpoint: $enumDecodeNullable(
        _$OnboardingCheckpointEnumMap,
        json['last_submitted_checkpoint'],
      ),
      nextRequiredCheckpoint: $enumDecodeNullable(
        _$OnboardingCheckpointEnumMap,
        json['next_required_checkpoint'],
      ),
      mode: $enumDecodeNullable(_$AstrologyModeEnumMap, json['mode']),
    );

const _$UserNameSourceEnumMap = {
  UserNameSource.socialDefault: 'social_default',
  UserNameSource.onboarding: 'onboarding',
};

const _$AccessModeEnumMap = {
  AccessMode.journal: 'journal',
  AccessMode.lifeMap: 'life_map',
};

const _$GenderEnumMap = {
  Gender.male: 'male',
  Gender.female: 'female',
  Gender.other: 'other',
  Gender.preferNotToSay: 'prefer_not_to_say',
};

const _$SexualOrientationEnumMap = {
  SexualOrientation.heterosexual: 'heterosexual',
  SexualOrientation.homosexual: 'homosexual',
  SexualOrientation.bisexual: 'bisexual',
  SexualOrientation.queer: 'queer',
  SexualOrientation.other: 'other',
  SexualOrientation.preferNotToSay: 'prefer_not_to_say',
};

const _$BirthTimeKnowledgeEnumMap = {
  BirthTimeKnowledge.known: 'known',
  BirthTimeKnowledge.unknown: 'unknown',
};

const _$InterpretationDomainEnumMap = {
  InterpretationDomain.summary: 'summary',
  InterpretationDomain.health: 'health',
  InterpretationDomain.career: 'career',
  InterpretationDomain.finance: 'finance',
  InterpretationDomain.love: 'love',
  InterpretationDomain.spiritual: 'spiritual',
};

const _$ReadingVoiceEnumEnumMap = {
  ReadingVoiceEnum.digitalSoulmate: 'digital_soulmate',
  ReadingVoiceEnum.warmFriend: 'warm_friend',
  ReadingVoiceEnum.practicalCoach: 'practical_coach',
  ReadingVoiceEnum.classicJyotishi: 'classic_jyotishi',
  ReadingVoiceEnum.poeticStoryteller: 'poetic_storyteller',
  ReadingVoiceEnum.beginnerFriendly: 'beginner_friendly',
};

const _$ReadingDepthEnumEnumMap = {
  ReadingDepthEnum.brief: 'brief',
  ReadingDepthEnum.balanced: 'balanced',
  ReadingDepthEnum.deep: 'deep',
};

const _$OnboardingCheckpointEnumMap = {
  OnboardingCheckpoint.profile: 'profile',
  OnboardingCheckpoint.birthDate: 'birthDate',
  OnboardingCheckpoint.birthPlace: 'birthPlace',
  OnboardingCheckpoint.birthTimeKnowledge: 'birthTimeKnowledge',
  OnboardingCheckpoint.birthTime: 'birthTime',
  OnboardingCheckpoint.preferences: 'preferences',
  OnboardingCheckpoint.readingLength: 'readingLength',
  OnboardingCheckpoint.consent: 'consent',
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};
