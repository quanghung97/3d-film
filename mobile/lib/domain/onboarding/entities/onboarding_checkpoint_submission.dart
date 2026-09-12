import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

/// Values available when submitting one server-owned onboarding checkpoint.
final class OnboardingCheckpointSubmission {
  const OnboardingCheckpointSubmission({
    required this.checkpoint,
    this.name,
    this.gender,
    this.sexualOrientation,
    this.birthDate,
    this.birthCity,
    this.timezone,
    this.birthLatitude,
    this.birthLongitude,
    this.birthTimeKnowledge,
    this.birthTime,
    this.selectedInterest,
    this.readingVoice,
    this.readingLength,
    this.tosAccepted,
    this.financeDisclaimerShown,
  });

  /// The only checkpoint whose fields may be written by this command.
  final OnboardingCheckpoint checkpoint;

  /// Profile name submitted at the `profile` checkpoint.
  final String? name;

  /// Optional profile gender submitted at the `profile` checkpoint.
  final Gender? gender;

  /// Optional orientation submitted at the `profile` checkpoint.
  final SexualOrientation? sexualOrientation;

  /// Calendar birth date submitted at the `birthDate` checkpoint.
  final DateTime? birthDate;

  /// Birth city submitted at the `birthPlace` checkpoint.
  final String? birthCity;

  /// IANA birth-place timezone submitted at the `birthPlace` checkpoint.
  final String? timezone;

  /// Optional birth-place latitude in decimal degrees.
  final double? birthLatitude;

  /// Optional birth-place longitude in decimal degrees.
  final double? birthLongitude;

  /// Explicit known/unknown answer submitted at `birthTimeKnowledge`.
  final BirthTimeKnowledge? birthTimeKnowledge;

  /// Canonical `HH:mm:ss` wall-clock value submitted at `birthTime`.
  final String? birthTime;

  /// The one MVP interest submitted with the `preferences` checkpoint.
  final OnboardingInterest? selectedInterest;

  /// Reading voice submitted with the `preferences` checkpoint.
  final OnboardingReadingVoice? readingVoice;

  /// Reading length submitted at the `readingLength` checkpoint.
  final OnboardingReadingLengthEnum? readingLength;

  /// Terms-of-service acknowledgement submitted at `consent`.
  final bool? tosAccepted;

  /// Finance-disclaimer acknowledgement submitted at `consent`.
  final bool? financeDisclaimerShown;
}
