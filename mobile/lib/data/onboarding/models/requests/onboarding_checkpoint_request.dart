import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

part 'onboarding_checkpoint_request.g.dart';

/// Wire body for one `PATCH /onboarding` checkpoint command.
final class OnboardingCheckpointRequest {
  const OnboardingCheckpointRequest._({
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

  /// Required `checkpoint` command using the backend's camel-case value.
  final OnboardingCheckpoint checkpoint;

  /// `name` belongs only to `profile`; a server-validation error handles null.
  final String? name;

  /// Optional `gender` belongs to `profile`; null explicitly clears a choice.
  final Gender? gender;

  /// Optional `sexual_orientation` belongs to `profile`; null clears a choice.
  final SexualOrientation? sexualOrientation;

  /// `birth_date` is an ISO calendar value for the `birthDate` checkpoint.
  final String? birthDate;

  /// `birth_city` is the non-empty city value for the `birthPlace` checkpoint.
  final String? birthCity;

  /// `timezone` is an IANA identifier for the `birthPlace` checkpoint.
  final String? timezone;

  /// `birth_latitude` is an optional decimal-degree coordinate paired with longitude.
  final double? birthLatitude;

  /// `birth_longitude` is an optional decimal-degree coordinate paired with latitude.
  final double? birthLongitude;

  /// `birth_time_knowledge` is `known` or `unknown` for its dedicated checkpoint.
  final BirthTimeKnowledge? birthTimeKnowledge;

  /// `birth_time` is a canonical `HH:mm:ss` wall-clock value for `birthTime`.
  final String? birthTime;

  /// `selected_interest` is exactly one allowed MVP interest for `preferences`.
  final OnboardingInterest? selectedInterest;

  /// `reading_voice` is the closed preference value paired with the interest.
  final OnboardingReadingVoice? readingVoice;

  /// `reading_length` is the closed length value for `readingLength`.
  final OnboardingReadingLengthEnum? readingLength;

  /// `tos_accepted` must be true on the final `consent` checkpoint.
  final bool? tosAccepted;

  /// `finance_disclaimer_shown` must be true on final `consent`.
  final bool? financeDisclaimerShown;

  /// Creates the request while retaining the declared checkpoint verbatim.
  factory OnboardingCheckpointRequest.fromSubmission(
    OnboardingCheckpointSubmission submission,
  ) => OnboardingCheckpointRequest._(
    checkpoint: submission.checkpoint,
    name: submission.name,
    gender: submission.gender,
    sexualOrientation: submission.sexualOrientation,
    birthDate: submission.birthDate?.toYYYYMMDD(),
    birthCity: submission.birthCity,
    timezone: submission.timezone,
    birthLatitude: submission.birthLatitude,
    birthLongitude: submission.birthLongitude,
    birthTimeKnowledge: submission.birthTimeKnowledge,
    birthTime: submission.birthTime,
    selectedInterest: submission.selectedInterest,
    readingVoice: submission.readingVoice,
    readingLength: submission.readingLength,
    tosAccepted: submission.tosAccepted,
    financeDisclaimerShown: submission.financeDisclaimerShown,
  );

  /// Serializes only the fields the declared checkpoint is allowed to mutate.
  Map<String, dynamic> toJson() {
    final wire = _OnboardingCheckpointRequestWire(
      checkpoint: checkpoint,
      name: name,
      gender: gender,
      sexualOrientation: sexualOrientation,
      birthDate: birthDate,
      birthCity: birthCity,
      timezone: timezone,
      birthLatitude: birthLatitude,
      birthLongitude: birthLongitude,
      birthTimeKnowledge: birthTimeKnowledge,
      birthTime: birthTime,
      selectedInterest: selectedInterest,
      readingVoice: readingVoice,
      readingLength: readingLength,
      tosAccepted: tosAccepted,
      financeDisclaimerShown: financeDisclaimerShown,
    ).toJson();

    return switch (checkpoint) {
      OnboardingCheckpoint.profile => {
        'checkpoint': wire['checkpoint'],
        'name': wire['name'],
        'gender': wire['gender'],
        'sexual_orientation': wire['sexual_orientation'],
      },
      OnboardingCheckpoint.birthDate => {
        'checkpoint': wire['checkpoint'],
        'birth_date': wire['birth_date'],
      },
      OnboardingCheckpoint.birthPlace => {
        'checkpoint': wire['checkpoint'],
        'birth_city': wire['birth_city'],
        'timezone': wire['timezone'],
        'birth_latitude': wire['birth_latitude'],
        'birth_longitude': wire['birth_longitude'],
      },
      OnboardingCheckpoint.birthTimeKnowledge => {
        'checkpoint': wire['checkpoint'],
        'birth_time_knowledge': wire['birth_time_knowledge'],
      },
      OnboardingCheckpoint.birthTime => {
        'checkpoint': wire['checkpoint'],
        'birth_time': wire['birth_time'],
      },
      OnboardingCheckpoint.preferences => {
        'checkpoint': wire['checkpoint'],
        'selected_interest': wire['selected_interest'],
        'reading_voice': wire['reading_voice'],
      },
      OnboardingCheckpoint.readingLength => {
        'checkpoint': wire['checkpoint'],
        'reading_length': wire['reading_length'],
      },
      OnboardingCheckpoint.consent => {
        'checkpoint': wire['checkpoint'],
        'tos_accepted': wire['tos_accepted'],
        'finance_disclaimer_shown': wire['finance_disclaimer_shown'],
      },
    };
  }
}

@JsonSerializable(includeIfNull: false)
class _OnboardingCheckpointRequestWire {
  const _OnboardingCheckpointRequestWire({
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

  final OnboardingCheckpoint checkpoint;
  final String? name;
  final Gender? gender;
  @JsonKey(name: 'sexual_orientation')
  final SexualOrientation? sexualOrientation;
  @JsonKey(name: 'birth_date')
  final String? birthDate;
  @JsonKey(name: 'birth_city')
  final String? birthCity;
  final String? timezone;
  @JsonKey(name: 'birth_latitude')
  final double? birthLatitude;
  @JsonKey(name: 'birth_longitude')
  final double? birthLongitude;
  @JsonKey(name: 'birth_time_knowledge')
  final BirthTimeKnowledge? birthTimeKnowledge;
  @JsonKey(name: 'birth_time')
  final String? birthTime;
  @JsonKey(name: 'selected_interest')
  final OnboardingInterest? selectedInterest;
  @JsonKey(name: 'reading_voice')
  final OnboardingReadingVoice? readingVoice;
  @JsonKey(name: 'reading_length')
  final OnboardingReadingLengthEnum? readingLength;
  @JsonKey(name: 'tos_accepted')
  final bool? tosAccepted;
  @JsonKey(name: 'finance_disclaimer_shown')
  final bool? financeDisclaimerShown;

  Map<String, dynamic> toJson() =>
      _$OnboardingCheckpointRequestWireToJson(this);
}
