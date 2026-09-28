import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

/// Converts the server-owned resume checkpoint into a physical [PageView]
/// index. `preferences` intentionally opens the interests page; its command
/// is submitted only after the following reading-voice page.
abstract final class OnboardingCheckpointPage {
  static int? pageIndexFor(OnboardingCheckpoint? checkpoint) =>
      switch (checkpoint) {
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

  /// Maps the visible one-based progress segment to the first physical page
  /// represented by that segment. Reading voice is part of semantic step six.
  static int? pageIndexForSemanticStep(int step) => switch (step) {
    AppConstants.onboardingProfileStep =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingProfilePhysicalPage,
      ),
    AppConstants.onboardingBirthDateStep =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthDatePhysicalPage,
      ),
    AppConstants.onboardingAddressStep =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingAddressPhysicalPage,
      ),
    AppConstants.onboardingBirthTimeStep =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthTimePhysicalPage,
      ),
    AppConstants.onboardingBirthTimePickerStep =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthTimePickerPhysicalPage,
      ),
    AppConstants.onboardingInterestsStep =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingInterestsPhysicalPage,
      ),
    AppConstants.onboardingReadingLengthStep =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingReadingLengthPhysicalPage,
      ),
    AppConstants.onboardingConsentStep =>
      AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingConsentPhysicalPage,
      ),
    _ => null,
  };

  /// Zero-based segments forming the contiguous saved prefix of the flow.
  ///
  /// A later stale value never lights a segment after the first missing answer:
  /// the backend's checkpoint order is authoritative for progress.
  static Set<int> completedSegmentIndexes(UserEntity? user) {
    if (user == null) return const {};

    final completed = <int>{};
    void add(int semanticStep) => completed.add(semanticStep - 1);

    if (user.profileSubmittedAt == null || !user.isCompleteProfileStep) {
      return completed;
    }
    add(AppConstants.onboardingProfileStep);

    if (!user.isCompleteBirthDateStep) return completed;
    add(AppConstants.onboardingBirthDateStep);

    if (!user.isCompleteBirthPlaceStep) return completed;
    add(AppConstants.onboardingAddressStep);

    if (!user.isCompleteBirthTimeKnowledgeStep) return completed;
    add(AppConstants.onboardingBirthTimeStep);

    if (user.birthTimeKnowledge == BirthTimeKnowledge.known) {
      if (user.birthHour == null || user.birthMinute == null) return completed;
      add(AppConstants.onboardingBirthTimePickerStep);
    }

    if (!user.isCompletePreferencesStep) return completed;
    add(AppConstants.onboardingInterestsStep);

    if (user.readingLength == null) return completed;
    add(AppConstants.onboardingReadingLengthStep);

    if (!user.consentAccepted) return completed;
    add(AppConstants.onboardingConsentStep);

    return completed;
  }
}
