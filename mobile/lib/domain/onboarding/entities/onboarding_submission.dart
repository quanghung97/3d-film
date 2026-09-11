import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

/// Values collected by onboarding and submitted to the backend in one call.
///
/// This is a domain value so the BLoC does not depend on Retrofit/Dio DTOs.
final class OnboardingSubmission {
  const OnboardingSubmission({
    required this.name,
    required this.gender,
    required this.sexualOrientation,
    required this.preferredInterpretationStyle,
    required this.preferredInterpretationLength,
    required this.selectedInterest,
    required this.birthTimeKnown,
    required this.birthDate,
    required this.birthCity,
    required this.timezone,
    required this.tosAccepted,
    required this.financeDisclaimerShown,
    this.birthTime,
    this.birthLatitude,
    this.birthLongitude,
  });

  final String name;
  final Gender gender;
  final SexualOrientation sexualOrientation;
  final OnboardingReadingVoice? preferredInterpretationStyle;
  final OnboardingReadingLengthEnum? preferredInterpretationLength;
  final OnboardingInterest selectedInterest;
  final bool birthTimeKnown;
  final String birthDate;
  final String? birthTime;
  final String birthCity;
  final String timezone;
  final double? birthLatitude;
  final double? birthLongitude;
  final bool tosAccepted;
  final bool financeDisclaimerShown;
}
