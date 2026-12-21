// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_local.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserLocal _$UserLocalFromJson(Map<String, dynamic> json) => UserLocal(
  id: json['id'] as String,
  isNewUser: json['is_new_user'] as bool? ?? false,
  hasCompletedOnboarding: json['has_completed_onboarding'] as bool? ?? false,
  language: json['language'] as String? ?? 'en',
  mode: $enumDecodeNullable(_$AstrologyModeEnumMap, json['mode']),
  timezone: json['timezone'] as String?,
  accessMode: $enumDecodeNullable(_$AccessModeEnumMap, json['access_mode']),
  email: json['email'] as String?,
  name: json['name'] as String?,
  nameSource: $enumDecodeNullable(_$UserNameSourceEnumMap, json['name_source']),
  avatarUrl: json['avatar_url'] as String?,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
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
  hasVerifiedChart: json['has_verified_chart'] as bool?,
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
);

Map<String, dynamic> _$UserLocalToJson(UserLocal instance) => <String, dynamic>{
  'id': instance.id,
  'is_new_user': instance.isNewUser,
  'has_completed_onboarding': instance.hasCompletedOnboarding,
  'language': instance.language,
  'mode': _$AstrologyModeEnumMap[instance.mode],
  'timezone': instance.timezone,
  'access_mode': _$AccessModeEnumMap[instance.accessMode],
  'email': instance.email,
  'name': instance.name,
  'name_source': _$UserNameSourceEnumMap[instance.nameSource],
  'avatar_url': instance.avatarUrl,
  'gender': _$GenderEnumMap[instance.gender],
  'birth_date': instance.birthDate?.toIso8601String(),
  'birth_city': instance.birthCity,
  'birth_timezone': instance.birthTimezone,
  'birth_latitude': instance.birthLatitude,
  'birth_longitude': instance.birthLongitude,
  'birth_time_knowledge':
      _$BirthTimeKnowledgeEnumMap[instance.birthTimeKnowledge],
  'birth_hour': instance.birthHour,
  'birth_minute': instance.birthMinute,
  'interests': instance.interests
      ?.map((e) => _$InterpretationDomainEnumMap[e]!)
      .toList(),
  'reading_voice': _$ReadingVoiceEnumEnumMap[instance.readingVoice],
  'reading_length': _$ReadingDepthEnumEnumMap[instance.readingLength],
  'is_pro': instance.isPro,
  'has_journal_pin': instance.hasJournalPin,
  'has_verified_chart': instance.hasVerifiedChart,
  'consent_accepted': instance.consentAccepted,
  'profile_submitted_at': instance.profileSubmittedAt?.toIso8601String(),
  'last_submitted_checkpoint':
      _$OnboardingCheckpointEnumMap[instance.lastSubmittedCheckpoint],
  'next_required_checkpoint':
      _$OnboardingCheckpointEnumMap[instance.nextRequiredCheckpoint],
};

const _$AstrologyModeEnumMap = {
  AstrologyMode.western: 'western',
  AstrologyMode.vedic: 'vedic',
};

const _$AccessModeEnumMap = {
  AccessMode.journal: 'journal',
  AccessMode.lifeMap: 'life_map',
};

const _$UserNameSourceEnumMap = {
  UserNameSource.socialDefault: 'social_default',
  UserNameSource.onboarding: 'onboarding',
};

const _$GenderEnumMap = {
  Gender.male: 'male',
  Gender.female: 'female',
  Gender.other: 'other',
  Gender.preferNotToSay: 'prefer_not_to_say',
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
  ReadingVoiceEnum.beginnerFriendly: 'beginner_friendly',
  ReadingVoiceEnum.digitalSoulmate: 'digital_soulmate',
  ReadingVoiceEnum.warmFriend: 'warm_friend',
  ReadingVoiceEnum.practicalCoach: 'practical_coach',
  ReadingVoiceEnum.classicJyotishi: 'classic_jyotishi',
  ReadingVoiceEnum.poeticStoryteller: 'poetic_storyteller',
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
