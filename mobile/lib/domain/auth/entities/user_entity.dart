import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';

part 'user_entity.freezed.dart';

/// Pure-domain user, independent of any API/wire shape.
@freezed
abstract class UserEntity with _$UserEntity {
  const factory UserEntity({
    /// Stable user identifier assigned by the backend.
    required String id,

    /// Whether the social-login exchange created a new account.
    required bool isNewUser,

    /// Whether the user has completed the onboarding flow.
    required bool hasCompletedOnboarding,

    /// Preferred language stored for the user.
    required String language,

    /// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
    String? accessMode,

    /// Optional contact email when the current domain source provides one.
    String? email,

    /// User-facing display name.
    String? name,

    /// URL of the user's profile image, when available.
    String? avatarUrl,

    // -------------------------------------------------------------------------
    // Onboarding profile
    // -------------------------------------------------------------------------
    Gender? gender,

    SexualOrientation? sexualOrientation,

    DateTime? birthDate,

    BirthPlaceEntity? birthPlace,

    BirthTimeKnowledge? birthTimeKnowledge,

    /// Birth hour in 24-hour format: 0...23.
    int? birthHour,

    /// Birth minute: 0...59.
    int? birthMinute,

    List<OnboardingInterest>? interests,

    OnboardingReadingVoice? readingVoice,

    OnboardingReadingLengthEnum? readingLength,

    /// Whether the user currently has Pro entitlement.
    @Default(false) bool isPro,

    /// Whether required onboarding consent has been accepted.
    @Default(false) bool consentAccepted,
  }) = _UserEntity;
}

extension UserEntityX on UserEntity {
  int get targetOnboardingPageIndex {
    // Step 1 — Profile
    if (gender == null || sexualOrientation == null) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingProfilePhysicalPage,
      );
    }

    // Step 2 — Birth date
    if (birthDate == null) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthDatePhysicalPage,
      );
    }

    // Step 3 — Birth place
    if (birthPlace == null) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingAddressPhysicalPage,
      );
    }

    // Step 4 — Birth-time knowledge
    if (birthTimeKnowledge == null) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthTimePhysicalPage,
      );
    }

    // User knows their exact birth time but has not entered it yet.
    if (birthTimeKnowledge == BirthTimeKnowledge.known &&
        (birthHour == null || birthMinute == null)) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingBirthTimePickerPhysicalPage,
      );
    }

    // Step 5 — Interests
    if (interests == null || interests!.isEmpty) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingInterestsPhysicalPage,
      );
    }

    // Step 6 — Reading voice
    if (readingVoice == null) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingReadingVoicePhysicalPage,
      );
    }

    // Step 7 — Reading length
    if (readingLength == null) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingReadingLengthPhysicalPage,
      );
    }

    // Step 8 — Consent
    if (!consentAccepted) {
      return AppConstants.onboardingPageIndexForPhysicalPage(
        AppConstants.onboardingConsentPhysicalPage,
      );
    }

    // Data is complete. Normally AuthBloc should not route this user
    // into onboarding anymore.
    return AppConstants.onboardingPageIndexForPhysicalPage(
      AppConstants.onboardingConsentPhysicalPage,
    );
  }
}
