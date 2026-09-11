import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

export 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

/// The interpretation voices a user can choose after selecting interests.
extension OnboardingReadingVoiceDisplayName on OnboardingReadingVoice {
  String title(AppLocalizations l10n) => switch (this) {
    OnboardingReadingVoice.digitalSoulmate =>
      l10n.onboardingReadingVoiceDigitalSoulmateTitle,
    OnboardingReadingVoice.warmFriend =>
      l10n.onboardingReadingVoiceWarmFriendTitle,
    OnboardingReadingVoice.practicalCoach =>
      l10n.onboardingReadingVoicePracticalCoachTitle,
    OnboardingReadingVoice.classicJyotishi =>
      l10n.onboardingReadingVoiceClassicJyotishiTitle,
    OnboardingReadingVoice.poeticStoryteller =>
      l10n.onboardingReadingVoicePoeticStorytellerTitle,
    OnboardingReadingVoice.beginnerFriendly =>
      l10n.onboardingReadingVoiceBeginnerFriendlyTitle,
  };

  String description(AppLocalizations l10n) => switch (this) {
    OnboardingReadingVoice.digitalSoulmate =>
      l10n.onboardingReadingVoiceDigitalSoulmateDescription,
    OnboardingReadingVoice.warmFriend =>
      l10n.onboardingReadingVoiceWarmFriendDescription,
    OnboardingReadingVoice.practicalCoach =>
      l10n.onboardingReadingVoicePracticalCoachDescription,
    OnboardingReadingVoice.classicJyotishi =>
      l10n.onboardingReadingVoiceClassicJyotishiDescription,
    OnboardingReadingVoice.poeticStoryteller =>
      l10n.onboardingReadingVoicePoeticStorytellerDescription,
    OnboardingReadingVoice.beginnerFriendly =>
      l10n.onboardingReadingVoiceBeginnerFriendlyDescription,
  };
}
