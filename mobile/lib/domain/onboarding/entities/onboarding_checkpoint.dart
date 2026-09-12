import 'package:json_annotation/json_annotation.dart';

/// Server-owned progression commands accepted by `PATCH /onboarding`.
enum OnboardingCheckpoint {
  @JsonValue('profile')
  profile,
  @JsonValue('birthDate')
  birthDate,
  @JsonValue('birthPlace')
  birthPlace,
  @JsonValue('birthTimeKnowledge')
  birthTimeKnowledge,
  @JsonValue('birthTime')
  birthTime,
  @JsonValue('preferences')
  preferences,
  @JsonValue('readingLength')
  readingLength,
  @JsonValue('consent')
  consent,
}
