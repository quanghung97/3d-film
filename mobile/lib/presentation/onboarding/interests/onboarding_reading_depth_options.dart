import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

export 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

/// The reading lengths available after a user chooses their reading voice.
extension OnboardingReadingDepthDisplay on ReadingDepthEnum {
  String title(AppLocalizations l10n) => switch (this) {
    ReadingDepthEnum.brief => l10n.onboardingReadingLengthBriefTitle,
    ReadingDepthEnum.balanced =>
      l10n.onboardingReadingLengthBalancedTitle,
    ReadingDepthEnum.deep =>
      l10n.onboardingReadingLengthPracticalCoachTitle,
  };

  String description(AppLocalizations l10n) => switch (this) {
    ReadingDepthEnum.brief =>
      l10n.onboardingReadingLengthBriefDescription,
    ReadingDepthEnum.balanced =>
      l10n.onboardingReadingLengthBalancedDescription,
    ReadingDepthEnum.deep =>
      l10n.onboardingReadingLengthPracticalCoachDescription,
  };
}
