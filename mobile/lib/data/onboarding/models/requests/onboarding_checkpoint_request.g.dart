// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_checkpoint_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OnboardingCheckpointRequestWire _$OnboardingCheckpointRequestWireFromJson(
  Map<String, dynamic> json,
) => _OnboardingCheckpointRequestWire(
  checkpoint: $enumDecode(_$OnboardingCheckpointEnumMap, json['checkpoint']),
  name: json['name'] as String?,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
  sexualOrientation: $enumDecodeNullable(
    _$SexualOrientationEnumMap,
    json['sexual_orientation'],
  ),
  birthDate: json['birth_date'] as String?,
  birthCity: json['birth_city'] as String?,
  timezone: json['timezone'] as String?,
  birthLatitude: (json['birth_latitude'] as num?)?.toDouble(),
  birthLongitude: (json['birth_longitude'] as num?)?.toDouble(),
  birthTimeKnowledge: $enumDecodeNullable(
    _$BirthTimeKnowledgeEnumMap,
    json['birth_time_knowledge'],
  ),
  birthTime: json['birth_time'] as String?,
  selectedInterest: $enumDecodeNullable(
    _$OnboardingInterestEnumMap,
    json['selected_interest'],
  ),
  readingVoice: $enumDecodeNullable(
    _$OnboardingReadingVoiceEnumMap,
    json['reading_voice'],
  ),
  readingLength: $enumDecodeNullable(
    _$OnboardingReadingLengthEnumEnumMap,
    json['reading_length'],
  ),
  tosAccepted: json['tos_accepted'] as bool?,
  financeDisclaimerShown: json['finance_disclaimer_shown'] as bool?,
);

Map<String, dynamic> _$OnboardingCheckpointRequestWireToJson(
  _OnboardingCheckpointRequestWire instance,
) => <String, dynamic>{
  'checkpoint': _$OnboardingCheckpointEnumMap[instance.checkpoint]!,
  'name': ?instance.name,
  'gender': ?_$GenderEnumMap[instance.gender],
  'sexual_orientation': ?_$SexualOrientationEnumMap[instance.sexualOrientation],
  'birth_date': ?instance.birthDate,
  'birth_city': ?instance.birthCity,
  'timezone': ?instance.timezone,
  'birth_latitude': ?instance.birthLatitude,
  'birth_longitude': ?instance.birthLongitude,
  'birth_time_knowledge':
      ?_$BirthTimeKnowledgeEnumMap[instance.birthTimeKnowledge],
  'birth_time': ?instance.birthTime,
  'selected_interest': ?_$OnboardingInterestEnumMap[instance.selectedInterest],
  'reading_voice': ?_$OnboardingReadingVoiceEnumMap[instance.readingVoice],
  'reading_length':
      ?_$OnboardingReadingLengthEnumEnumMap[instance.readingLength],
  'tos_accepted': ?instance.tosAccepted,
  'finance_disclaimer_shown': ?instance.financeDisclaimerShown,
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

const _$OnboardingInterestEnumMap = {
  OnboardingInterest.health: 'health',
  OnboardingInterest.career: 'career',
  OnboardingInterest.finance: 'finance',
  OnboardingInterest.love: 'love',
  OnboardingInterest.spiritual: 'spiritual',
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
