import 'package:json_annotation/json_annotation.dart';

/// Interpretation voices shared by onboarding and authenticated API snapshots.
enum OnboardingReadingVoice {
  @JsonValue('digital_soulmate')
  digitalSoulmate,
  @JsonValue('warm_friend')
  warmFriend,
  @JsonValue('practical_coach')
  practicalCoach,
  @JsonValue('classic_jyotishi')
  classicJyotishi,
  @JsonValue('poetic_storyteller')
  poeticStoryteller,
  @JsonValue('beginner_friendly')
  beginnerFriendly,
}

/// Reading lengths shared by onboarding and authenticated API snapshots.
enum OnboardingReadingLengthEnum {
  @JsonValue('brief')
  brief,
  @JsonValue('balanced')
  balanced,
  @JsonValue('deep')
  deep,
}
