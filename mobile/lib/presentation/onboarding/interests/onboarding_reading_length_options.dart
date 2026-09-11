import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

export 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

/// The reading lengths available after a user chooses their reading voice.
extension OnboardingReadingLengthDisplay on OnboardingReadingLengthEnum {
  String title(AppLocalizations l10n) => switch (this) {
    OnboardingReadingLengthEnum.brief => l10n.onboardingReadingLengthBriefTitle,
    OnboardingReadingLengthEnum.balanced =>
      l10n.onboardingReadingLengthBalancedTitle,
    OnboardingReadingLengthEnum.deep =>
      l10n.onboardingReadingLengthPracticalCoachTitle,
  };

  String description(AppLocalizations l10n) => switch (this) {
    OnboardingReadingLengthEnum.brief =>
      l10n.onboardingReadingLengthBriefDescription,
    OnboardingReadingLengthEnum.balanced =>
      l10n.onboardingReadingLengthBalancedDescription,
    OnboardingReadingLengthEnum.deep =>
      l10n.onboardingReadingLengthPracticalCoachDescription,
  };
}
