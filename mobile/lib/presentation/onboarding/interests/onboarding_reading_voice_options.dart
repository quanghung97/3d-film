import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

export 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

/// The interpretation voices a user can choose after selecting interests.
extension OnboardingReadingVoiceDisplayName on ReadingVoiceEnum {
  String title(AppLocalizations l10n) => switch (this) {
    ReadingVoiceEnum.digitalSoulmate =>
      l10n.onboardingReadingVoiceDigitalSoulmateTitle,
    ReadingVoiceEnum.warmFriend =>
      l10n.onboardingReadingVoiceWarmFriendTitle,
    ReadingVoiceEnum.practicalCoach =>
      l10n.onboardingReadingVoicePracticalCoachTitle,
    ReadingVoiceEnum.classicJyotishi =>
      l10n.onboardingReadingVoiceClassicJyotishiTitle,
    ReadingVoiceEnum.poeticStoryteller =>
      l10n.onboardingReadingVoicePoeticStorytellerTitle,
    ReadingVoiceEnum.beginnerFriendly =>
      l10n.onboardingReadingVoiceBeginnerFriendlyTitle,
  };

  String description(AppLocalizations l10n) => switch (this) {
    ReadingVoiceEnum.digitalSoulmate =>
      l10n.onboardingReadingVoiceDigitalSoulmateDescription,
    ReadingVoiceEnum.warmFriend =>
      l10n.onboardingReadingVoiceWarmFriendDescription,
    ReadingVoiceEnum.practicalCoach =>
      l10n.onboardingReadingVoicePracticalCoachDescription,
    ReadingVoiceEnum.classicJyotishi =>
      l10n.onboardingReadingVoiceClassicJyotishiDescription,
    ReadingVoiceEnum.poeticStoryteller =>
      l10n.onboardingReadingVoicePoeticStorytellerDescription,
    ReadingVoiceEnum.beginnerFriendly =>
      l10n.onboardingReadingVoiceBeginnerFriendlyDescription,
  };
}
