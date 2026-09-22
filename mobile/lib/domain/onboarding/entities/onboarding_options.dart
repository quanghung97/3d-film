import 'package:json_annotation/json_annotation.dart';

/// Gender values collected by the onboarding profile step.
enum Gender {
  @JsonValue('male')
  male,
  @JsonValue('female')
  female,
  @JsonValue('other')
  other,
  @JsonValue('prefer_not_to_say')
  preferNotToSay,
}

/// Sexual-orientation values collected by the onboarding profile step.
enum SexualOrientation {
  @JsonValue('heterosexual')
  heterosexual,
  @JsonValue('homosexual')
  homosexual,
  @JsonValue('bisexual')
  bisexual,
  @JsonValue('queer')
  queer,
  @JsonValue('other')
  other,
  @JsonValue('prefer_not_to_say')
  preferNotToSay,
}

/// Life domains available for the onboarding interests step.
enum InterpretationDomain {
  @JsonValue('summary')
  summary,

  @JsonValue('health')
  health,
  @JsonValue('career')
  career,
  @JsonValue('finance')
  finance,
  @JsonValue('love')
  love,
  @JsonValue('spiritual')
  spiritual;

  static List<InterpretationDomain> get onboardingValues => [
    health,
    career,
    finance,
    love,
    spiritual,
  ];
  static List<InterpretationDomain> lifeMapTabs(
    List<InterpretationDomain> userInterests,
  ) {
    final prioritized = userInterests.toSet();

    return [
      summary,
      ...userInterests,
      ...values.where(
        (interest) => !prioritized.contains(interest) && interest != summary,
      ),
    ];
  }
}

/// The user's explicit answer about knowing their exact birth time.
enum BirthTimeKnowledge {
  @JsonValue('known')
  known,
  @JsonValue('unknown')
  unknown,
}
