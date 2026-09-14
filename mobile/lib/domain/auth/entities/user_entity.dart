import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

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

    /// Partial birthplace city from the canonical server snapshot.
    String? birthCity,

    /// Partial birthplace IANA timezone from the canonical server snapshot.
    String? birthTimezone,

    /// Partial birthplace latitude in decimal degrees, when available.
    double? birthLatitude,

    /// Partial birthplace longitude in decimal degrees, when available.
    double? birthLongitude,

    BirthTimeKnowledge? birthTimeKnowledge,

    /// Birth hour in 24-hour format: 0...23.
    int? birthHour,

    /// Birth minute: 0...59.
    int? birthMinute,

    List<OnboardingInterest>? interests,

    OnboardingReadingVoice? readingVoice,

    OnboardingReadingLengthEnum? readingLength,

    /// Server-resolved entitlement tier.
    @Default(PaymentPlan.free) PaymentPlan plan,

    /// Whether required onboarding consent has been accepted.
    @Default(false) bool consentAccepted,

    /// Provenance of the current name, if the backend has recorded one.
    UserNameSource? nameSource,

    /// Sole durable proof that the user submitted the Profile checkpoint.
    DateTime? profileSubmittedAt,

    /// Last successfully persisted checkpoint, retained only for audit display.
    OnboardingCheckpoint? lastSubmittedCheckpoint,

    /// Authoritative server-derived resume target; null after completion.
    OnboardingCheckpoint? nextRequiredCheckpoint,
  }) = _UserEntity;
}

/// Source of the canonical profile name supplied by the backend.
enum UserNameSource {
  @JsonValue('social_default')
  socialDefault,
  @JsonValue('onboarding')
  onboarding,
}
