import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';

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

    /// Account notification IANA zone last confirmed by the server, independent
    /// of [birthTimezone]; null means unknown in an older snapshot or cache.
    String? timezone,

    /// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
    AccessMode? accessMode,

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

    List<InterpretationDomain>? interests,

    ReadingVoiceEnum? readingVoice,

    ReadingDepthEnum? readingLength,

    /// Server-resolved entitlement tier.
    @Default(PaymentPlan.free) PaymentPlan plan,

    /// REQ-JOUR-003 — whether The Priest may read journal entries for
    /// context. The Profile toggle renders from this, so it survives a
    /// reinstall instead of defaulting to off for a user who opted in.
    @Default(false) bool journalAiOptin,

    /// Whether the account has configured a journal PIN. Null means the
    /// snapshot predates this additive field, so callers should fall back to
    /// the journal status endpoint.
    bool? hasJournalPin,

    /// Whether Life Map and Film can use a verified natal chart. Null means
    /// the snapshot predates this additive field; only `false` reopens
    /// birth-time onboarding.
    bool? hasVerifiedChart,

    /// Whether required onboarding consent has been accepted.
    @Default(false) bool consentAccepted,

    /// Provenance of the current name, if the backend has recorded one.
    UserNameSource? nameSource,

    /// Sole durable proof that the user submitted the Profile checkpoint.
    DateTime? profileSubmittedAt,

    /// Last successfully persisted checkpoint, retained only for audit display.
    OnboardingCheckpoint? lastSubmittedCheckpoint,

    /// Server-provided resume hint retained for transport compatibility.
    /// Mobile navigation uses [computedNextRequiredCheckpoint] instead.
    OnboardingCheckpoint? nextRequiredCheckpoint,

    AstrologyMode? mode,
  }) = _UserEntity;

  factory UserEntity.empty() => const UserEntity(
    readingVoice: ReadingVoiceEnum.beginnerFriendly,
    readingLength: ReadingDepthEnum.brief,
    id: '',
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: '',
  );
}

extension UserEntityDefaults on UserEntity {
  /// Rectification can verify a real time while retaining the original unknown
  /// onboarding answer, so eligibility follows saved time and server access.
  bool get hasVerifiedBirthTime =>
      accessMode == AccessMode.lifeMap &&
      birthHour != null &&
      birthMinute != null;

  /// A finished onboarding without a verified chart (the retired journal
  /// mode, or a server-reported missing time/chart) must verify its birth
  /// time before the app can open Home.
  bool get needsBirthTimeCompletion =>
      hasCompletedOnboarding &&
      (accessMode == AccessMode.journal || hasVerifiedChart == false);

  bool get isCompleteProfileStep =>
      name?.trim().isNotEmpty == true && gender != null;

  bool get isCompleteBirthDateStep => birthDate != null;

  bool get isCompleteBirthPlaceStep =>
      birthCity?.trim().isNotEmpty == true &&
      birthTimezone?.trim().isNotEmpty == true &&
      (birthLatitude == null) == (birthLongitude == null);

  bool get isCompleteBirthTimeKnowledgeStep => birthTimeKnowledge != null;

  bool get isCompleteBirthTimeStep =>
      birthTimeKnowledge == BirthTimeKnowledge.unknown ||
      (birthTimeKnowledge == BirthTimeKnowledge.known &&
          birthHour != null &&
          birthMinute != null);

  bool get isCompletePreferencesStep =>
      interests?.length == 1 && readingVoice != null;

  /// Returns the server-owned resume checkpoint when present. The local data
  /// fallback is only for older cached snapshots that predate this field.
  OnboardingCheckpoint? get computedNextRequiredCheckpoint {
    if (hasCompletedOnboarding) return null;
    if (nextRequiredCheckpoint != null) return nextRequiredCheckpoint;
    if (profileSubmittedAt == null || !isCompleteProfileStep) {
      return OnboardingCheckpoint.profile;
    }
    if (!isCompleteBirthDateStep) return OnboardingCheckpoint.birthDate;
    if (!isCompleteBirthPlaceStep) return OnboardingCheckpoint.birthPlace;
    if (!isCompleteBirthTimeKnowledgeStep) {
      return OnboardingCheckpoint.birthTimeKnowledge;
    }
    if (!isCompleteBirthTimeStep) return OnboardingCheckpoint.birthTime;
    if (!isCompletePreferencesStep) return OnboardingCheckpoint.preferences;
    if (readingLength == null) return OnboardingCheckpoint.readingLength;

    return OnboardingCheckpoint.consent;
  }

  bool get isPro => plan == PaymentPlan.pro;

  AstrologyMode get astrologyMode => mode ?? AstrologyMode.western;
}

/// Source of the canonical profile name supplied by the backend.
enum UserNameSource {
  @JsonValue('social_default')
  socialDefault,
  @JsonValue('onboarding')
  onboarding,
}
