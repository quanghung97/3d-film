import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/l10n/app_localizations.dart';

export 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

extension GenderDisplayName on Gender {
  String displayName(AppLocalizations l10n) => switch (this) {
    Gender.male => l10n.onboardingGenderMale,
    Gender.female => l10n.onboardingGenderFemale,
    Gender.other => l10n.onboardingGenderOther,
    Gender.preferNotToSay => l10n.onboardingGenderPreferNotToSay,
  };
}

extension GenderOptionKey on Gender {
  String get optionKey => switch (this) {
    Gender.male => 'male',
    Gender.female => 'female',
    Gender.other => 'other',
    Gender.preferNotToSay => 'prefer_not_to_say',
  };
}
