import 'package:json_annotation/json_annotation.dart';

/// Gender values collected by the onboarding profile step.
enum Gender {
  @JsonValue('male')
  male,
  @JsonValue('female')
  female,
  @JsonValue('prefer_not_to_say')
  preferNotToSay,
}

/// Sexual-orientation values collected by the onboarding profile step.
enum SexualOrientation {
  @JsonValue('heterosexuality')
  heterosexuality,
  @JsonValue('homosexuality')
  homosexuality,
  @JsonValue('bisexuality')
  bisexuality,
  @JsonValue('asexuality')
  asexuality,
  @JsonValue('prefer_not_to_say')
  preferNotToSay,
}

/// Life domains available for the onboarding interests step.
enum OnboardingInterest {
  @JsonValue('health')
  health,
  @JsonValue('career')
  career,
  @JsonValue('finance')
  finance,
  @JsonValue('spiritual')
  spirituality,
  @JsonValue('love')
  lovePartnership,
  // The onboarding UI keeps these choices distinct while the current API
  // groups both under the supported spiritual domain.
  @JsonValue('spiritual')
  family,
  @JsonValue('spiritual')
  fengShuiLifestyle,
}
