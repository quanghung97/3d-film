import 'package:lifelight/l10n/app_localizations.dart';

/// The gender values collected by the onboarding profile step.
enum Gender { male, female, preferNotToSay }

extension GenderDisplayName on Gender {
  String displayName(AppLocalizations l10n) => switch (this) {
    Gender.male => l10n.onboardingGenderMale,
    Gender.female => l10n.onboardingGenderFemale,
    Gender.preferNotToSay => l10n.onboardingGenderPreferNotToSay,
  };
}

extension GenderWireValue on Gender {
  String get toWireValue => switch (this) {
    Gender.male => 'male',
    Gender.female => 'female',
    Gender.preferNotToSay => 'prefer_not_to_say',
  };
}

/// The sexual-orientation values collected by the onboarding profile step.
enum SexualOrientation {
  heterosexuality,
  homosexuality,
  bisexuality,
  asexuality,
  preferNotToSay,
}

extension SexualOrientationDisplayName on SexualOrientation {
  String displayName(AppLocalizations l10n) => switch (this) {
    SexualOrientation.heterosexuality =>
      l10n.onboardingOrientationHeterosexuality,
    SexualOrientation.homosexuality => l10n.onboardingOrientationHomosexuality,
    SexualOrientation.bisexuality => l10n.onboardingOrientationBisexuality,
    SexualOrientation.asexuality => l10n.onboardingOrientationAsexuality,
    SexualOrientation.preferNotToSay =>
      l10n.onboardingOrientationPreferNotToSay,
  };
}

extension SexualOrientationWireValue on SexualOrientation {
  String get toWireValue => switch (this) {
    SexualOrientation.heterosexuality => 'heterosexuality',
    SexualOrientation.homosexuality => 'homosexuality',
    SexualOrientation.bisexuality => 'bisexuality',
    SexualOrientation.asexuality => 'asexuality',
    SexualOrientation.preferNotToSay => 'prefer_not_to_say',
  };
}
