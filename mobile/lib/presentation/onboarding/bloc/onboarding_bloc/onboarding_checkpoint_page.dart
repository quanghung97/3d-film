import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';

/// Converts the server-owned resume checkpoint into a physical [PageView]
/// index. `preferences` intentionally opens the interests page; its command
/// is submitted only after the following reading-voice page.
abstract final class OnboardingCheckpointPage {
  static int? pageIndexFor(OnboardingCheckpoint? checkpoint) => switch (
    checkpoint
  ) {
    OnboardingCheckpoint.profile =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingProfilePhysicalPage,
      ),
    OnboardingCheckpoint.birthDate =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthDatePhysicalPage,
      ),
    OnboardingCheckpoint.birthPlace =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingAddressPhysicalPage,
      ),
    OnboardingCheckpoint.birthTimeKnowledge =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthTimePhysicalPage,
      ),
    OnboardingCheckpoint.birthTime =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthTimePickerPhysicalPage,
      ),
    OnboardingCheckpoint.preferences =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingInterestsPhysicalPage,
      ),
    OnboardingCheckpoint.readingLength =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingReadingLengthPhysicalPage,
      ),
    OnboardingCheckpoint.consent =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingConsentPhysicalPage,
      ),
    null => null,
  };
}
