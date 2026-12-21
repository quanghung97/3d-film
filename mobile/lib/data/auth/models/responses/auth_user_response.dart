import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';

part 'auth_user_response.freezed.dart';
part 'auth_user_response.g.dart';

/// `user` payload returned by the backend auth endpoints.
@Freezed(fromJson: true, toJson: false)
abstract class AuthUserResponse with _$AuthUserResponse {
  const factory AuthUserResponse({
    /// Stable user identifier assigned by the backend.
    @JsonKey(name: 'user_id') required String userId,

    /// True when this social-auth request created the user account.
    @JsonKey(name: 'is_new_user') required bool isNewUser,

    /// True after the user has completed the onboarding flow.
    @JsonKey(name: 'has_completed_onboarding')
    required bool hasCompletedOnboarding,

    /// Preferred language stored for the user.
    required String language,

    /// Account notification IANA zone under `timezone`, independent of
    /// `birth_timezone`; null/absence means an older snapshot has no device zone.
    String? timezone,

    /// Identity email under the `email` key; null does not imply Profile completion.
    String? email,

    /// User-facing display name, when available.
    String? name,

    /// `name_source` records whether social login or onboarding supplied
    /// [name]. Null/absence is safe; an unknown non-null value fails fast.
    @JsonKey(name: 'name_source') UserNameSource? nameSource,

    /// Profile image URL, when available.
    @JsonKey(name: 'avatar_url') String? avatarUrl,

    /// Entry mode selected during onboarding (`journal` or `life_map`); null
    /// before consent. Unknown non-null access modes fail fast.
    @JsonKey(name: 'access_mode') AccessMode? accessMode,

    // -------------------------------------------------------------------------
    // Onboarding profile
    // -------------------------------------------------------------------------
    /// Optional `gender` using the documented F02 profile values.
    Gender? gender,

    /// Nullable ISO `birth_date` calendar value from the canonical snapshot.
    @JsonKey(name: 'birth_date') DateTime? birthDate,

    /// Nullable partial birthplace city from the `birth_city` wire key.
    @JsonKey(name: 'birth_city') String? birthCity,

    /// Nullable partial IANA birthplace zone from `birth_timezone`.
    @JsonKey(name: 'birth_timezone') String? birthTimezone,

    /// Nullable birthplace latitude in decimal degrees from `birth_latitude`.
    @JsonKey(name: 'birth_latitude') double? birthLatitude,

    /// Nullable birthplace longitude in decimal degrees from `birth_longitude`.
    @JsonKey(name: 'birth_longitude') double? birthLongitude,

    /// Explicit saved `birth_time_knowledge`; unknown wire values fail parsing.
    @JsonKey(name: 'birth_time_knowledge')
    BirthTimeKnowledge? birthTimeKnowledge,

    /// Nullable 24-hour birth-hour component from `birth_hour`.
    @JsonKey(name: 'birth_hour') int? birthHour,

    /// Nullable birth-minute component from `birth_minute`.
    @JsonKey(name: 'birth_minute') int? birthMinute,

    /// One-element canonical interest list; unknown enum values fail parsing.
    List<InterpretationDomain>? interests,

    /// Nullable `reading_voice` preference; unknown non-null values fail fast.
    @JsonKey(name: 'reading_voice') ReadingVoiceEnum? readingVoice,

    /// Nullable `reading_length` preference; unknown non-null values fail fast.
    @JsonKey(name: 'reading_length') ReadingDepthEnum? readingLength,

    /// `is_pro` entitlement flag; defaults to false only when absent.
    @JsonKey(name: 'is_pro') @Default(false) bool isPro,

    /// Whether the account has configured a journal PIN. This is a safe
    /// boolean projection; the PIN hash is never part of the response.
    @JsonKey(name: 'has_journal_pin') bool? hasJournalPin,

    /// REQ-JOUR-003 — whether The Priest may read journal entries for context.
    /// Defaults to false only when absent (older backends), which matches the
    /// column default.
    @JsonKey(name: 'journal_ai_optin') @Default(false) bool journalAiOptin,

    /// Additive `has_verified_chart`: true when life_map access has a verified
    /// birth time and Core chart ids. Null when absent (older backends).
    @JsonKey(name: 'has_verified_chart') bool? hasVerifiedChart,

    /// `consent_accepted` is true only after both mandatory consents commit.
    @JsonKey(name: 'consent_accepted') @Default(false) bool consentAccepted,

    /// Nullable ISO `profile_submitted_at` marker proving Profile submission.
    @JsonKey(name: 'profile_submitted_at') DateTime? profileSubmittedAt,

    /// Nullable audit-only `last_submitted_checkpoint`; unknown non-null
    /// checkpoint values fail fast instead of fabricating progress.
    @JsonKey(name: 'last_submitted_checkpoint')
    OnboardingCheckpoint? lastSubmittedCheckpoint,

    /// Nullable authoritative `next_required_checkpoint`; unknown non-null
    /// values fail fast and are never inferred locally.
    @JsonKey(name: 'next_required_checkpoint')
    OnboardingCheckpoint? nextRequiredCheckpoint,

    /// Nullable conversation `mode`; unknown non-null values fail fast.
    @JsonKey(name: 'mode') AstrologyMode? mode,
  }) = _AuthUserResponse;

  factory AuthUserResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthUserResponseFromJson(json);
}

extension AuthUserResponseMapping on AuthUserResponse {
  /// Maps the backend user snapshot to the domain user.
  ///
  UserEntity toEntity() {
    return UserEntity(
      id: userId,
      isNewUser: isNewUser,
      hasCompletedOnboarding: hasCompletedOnboarding,
      language: language,
      timezone: timezone,
      accessMode: accessMode,
      email: email,
      name: name,
      nameSource: nameSource,
      avatarUrl: avatarUrl,
      gender: gender,
      birthDate: birthDate,
      birthCity: birthCity,
      birthTimezone: birthTimezone,
      birthLatitude: birthLatitude,
      birthLongitude: birthLongitude,
      birthTimeKnowledge: birthTimeKnowledge,
      birthHour: birthHour,
      birthMinute: birthMinute,
      interests: interests,
      readingVoice: readingVoice,
      readingLength: readingLength,
      plan: isPro ? PaymentPlan.pro : PaymentPlan.free,
      hasJournalPin: hasJournalPin,
      hasVerifiedChart: hasVerifiedChart,
      journalAiOptin: journalAiOptin,
      consentAccepted: consentAccepted,
      profileSubmittedAt: profileSubmittedAt,
      lastSubmittedCheckpoint: lastSubmittedCheckpoint,
      nextRequiredCheckpoint: nextRequiredCheckpoint,
      mode: mode,
    );
  }
}
