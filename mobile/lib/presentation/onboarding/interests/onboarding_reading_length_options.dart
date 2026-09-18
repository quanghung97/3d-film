import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

export 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

/// The reading lengths available after a user chooses their reading voice.
extension OnboardingReadingLengthDisplay on ReadingLengthEnum {
  String title(AppLocalizations l10n) => switch (this) {
    ReadingLengthEnum.brief => l10n.onboardingReadingLengthBriefTitle,
    ReadingLengthEnum.balanced =>
      l10n.onboardingReadingLengthBalancedTitle,
    ReadingLengthEnum.deep =>
      l10n.onboardingReadingLengthPracticalCoachTitle,
  };

  String description(AppLocalizations l10n) => switch (this) {
    ReadingLengthEnum.brief =>
      l10n.onboardingReadingLengthBriefDescription,
    ReadingLengthEnum.balanced =>
      l10n.onboardingReadingLengthBalancedDescription,
    ReadingLengthEnum.deep =>
      l10n.onboardingReadingLengthPracticalCoachDescription,
  };
}
