import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';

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

    /// User-facing display name, when available.
    String? name,

    /// Profile image URL, when available.
    @JsonKey(name: 'avatar_url') String? avatarUrl,

    /// Entry mode selected during onboarding (`journal` or `life_map`).
    @JsonKey(name: 'access_mode') String? accessMode,

    // -------------------------------------------------------------------------
    // Onboarding profile
    // -------------------------------------------------------------------------
    Gender? gender,

    @JsonKey(name: 'sexual_orientation') SexualOrientation? sexualOrientation,

    @JsonKey(name: 'birth_date') DateTime? birthDate,

    @JsonKey(name: 'birth_time_knowledge')
    BirthTimeKnowledge? birthTimeKnowledge,

    @JsonKey(name: 'birth_hour') int? birthHour,

    @JsonKey(name: 'birth_minute') int? birthMinute,

    List<OnboardingInterest>? interests,

    @JsonKey(name: 'reading_voice') OnboardingReadingVoice? readingVoice,

    @JsonKey(name: 'reading_length') OnboardingReadingLengthEnum? readingLength,

    @JsonKey(name: 'is_pro') @Default(false) bool isPro,

    @JsonKey(name: 'consent_accepted') @Default(false) bool consentAccepted,
  }) = _AuthUserResponse;

  factory AuthUserResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthUserResponseFromJson(json);
}

extension AuthUserResponseMapping on AuthUserResponse {
  /// Maps the backend user snapshot to the domain user.
  ///
  /// The auth response currently does not expose email, therefore
  /// [UserEntity.email] remains null.
  UserEntity toEntity() {
    return UserEntity(
      id: userId,
      isNewUser: isNewUser,
      hasCompletedOnboarding: hasCompletedOnboarding,
      language: language,
      accessMode: accessMode,
      name: name,
      avatarUrl: avatarUrl,
      gender: gender,
      sexualOrientation: sexualOrientation,
      birthDate: birthDate,
      birthTimeKnowledge: birthTimeKnowledge,
      birthHour: birthHour,
      birthMinute: birthMinute,
      interests: interests,
      readingVoice: readingVoice,
      readingLength: readingLength,
      isPro: isPro,
      consentAccepted: consentAccepted,
    );
  }
}
