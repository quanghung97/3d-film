import 'package:lifelight/l10n/app_localizations.dart';

/// The gender values collected by the onboarding profile step.
enum Gender { female, male, preferNotToSay }

extension GenderDisplayName on Gender {
  String displayName(AppLocalizations l10n) => switch (this) {
    Gender.female => l10n.onboardingGenderFemale,
    Gender.male => l10n.onboardingGenderMale,
    Gender.preferNotToSay => l10n.onboardingGenderPreferNotToSay,
  };
}

/// The sexual-orientation values collected by the onboarding profile step.
enum SexualOrientation {
  straight,
  gayLesbian,
  bisexual,
  heterosexuality,
  homosexuality,
  bisexuality,
  asexuality,
  preferNotToSay,
}

extension SexualOrientationDisplayName on SexualOrientation {
  String displayName(AppLocalizations l10n) => switch (this) {
    SexualOrientation.straight => l10n.onboardingOrientationStraight,
    SexualOrientation.gayLesbian => l10n.onboardingOrientationGayLesbian,
    SexualOrientation.bisexual => l10n.onboardingOrientationBisexual,
    SexualOrientation.heterosexuality =>
      l10n.onboardingOrientationHeterosexuality,
    SexualOrientation.homosexuality => l10n.onboardingOrientationHomosexuality,
    SexualOrientation.bisexuality => l10n.onboardingOrientationBisexuality,
    SexualOrientation.asexuality => l10n.onboardingOrientationAsexuality,
    SexualOrientation.preferNotToSay =>
      l10n.onboardingOrientationPreferNotToSay,
  };
}
