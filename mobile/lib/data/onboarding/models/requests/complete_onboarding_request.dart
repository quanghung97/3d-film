import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

part 'complete_onboarding_request.freezed.dart';
part 'complete_onboarding_request.g.dart';

/// Wire body for `POST /onboarding/complete`.
@Freezed(toJson: true, fromJson: false)
abstract class CompleteOnboardingRequest with _$CompleteOnboardingRequest {
  const factory CompleteOnboardingRequest({
    /// Display name supplied by the user.
    required String name,

    /// Gender enum serialized as its backend value.
    required Gender gender,

    /// Sexual-orientation enum serialized under `sexual_orientation`.
    @JsonKey(name: 'sexual_orientation')
    required SexualOrientation sexualOrientation,

    /// Selected interest serialized under `selected_interest`.
    @JsonKey(name: 'selected_interest')
    required OnboardingInterest selectedInterest,

    /// Whether the user knew their birth time.
    @JsonKey(name: 'birth_time_known') required bool birthTimeKnown,

    /// Birth date in `yyyy-MM-dd` format.
    @JsonKey(name: 'birth_date') required String birthDate,

    /// Birth city used for chart calculation.
    @JsonKey(name: 'birth_city') required String birthCity,

    /// IANA timezone associated with the birth location.
    required String timezone,

    /// Whether the user accepted the terms of service.
    @JsonKey(name: 'tos_accepted') required bool tosAccepted,

    /// Whether the finance disclaimer was shown and acknowledged.
    @JsonKey(name: 'finance_disclaimer_shown')
    required bool financeDisclaimerShown,

    /// Optional interpretation voice serialized as its backend value.
    @JsonKey(name: 'preferred_interpretation_style')
    OnboardingReadingVoice? preferredInterpretationStyle,

    /// Optional interpretation length serialized as its backend value.
    @JsonKey(name: 'preferred_interpretation_length')
    OnboardingReadingLengthEnum? preferredInterpretationLength,

    /// Optional birth time in `HH:mm:ss` format.
    @JsonKey(name: 'birth_time') String? birthTime,

    /// Optional birth latitude in decimal degrees.
    @JsonKey(name: 'birth_latitude') double? birthLatitude,

    /// Optional birth longitude in decimal degrees.
    @JsonKey(name: 'birth_longitude') double? birthLongitude,
  }) = _CompleteOnboardingRequest;

  factory CompleteOnboardingRequest.fromEntity(OnboardingSubmission value) =>
      CompleteOnboardingRequest(
        name: value.name,
        gender: value.gender,
        sexualOrientation: value.sexualOrientation,
        preferredInterpretationStyle: value.preferredInterpretationStyle,
        preferredInterpretationLength: value.preferredInterpretationLength,
        selectedInterest: value.selectedInterest,
        birthTimeKnown: value.birthTimeKnown,
        birthDate: value.birthDate,
        birthTime: value.birthTime,
        birthCity: value.birthCity,
        timezone: value.timezone,
        birthLatitude: value.birthLatitude,
        birthLongitude: value.birthLongitude,
        tosAccepted: value.tosAccepted,
        financeDisclaimerShown: value.financeDisclaimerShown,
      );
}
