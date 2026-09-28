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

  /// `name` is required for `profile` and omitted by other checkpoints.
  final String? name;

  /// Required for `profile`; omitted by other checkpoints.
  final Gender? gender;

  /// Required for `profile`; omitted by other checkpoints.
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
  final InterpretationDomain? selectedInterest;

  /// `reading_voice` is the closed preference value paired with the interest.
  final ReadingVoiceEnum? readingVoice;

  /// `reading_length` is the closed length value for `readingLength`.
  final ReadingDepthEnum? readingLength;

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

  /// Serializes the final consent acknowledgement with every known onboarding
  /// value, so the backend can persist a resumed user's missing checkpoints.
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
        if (wire['name'] != null) 'name': wire['name'],
        if (wire['gender'] != null) 'gender': wire['gender'],
        if (wire['sexual_orientation'] != null)
          'sexual_orientation': wire['sexual_orientation'],
        if (wire['birth_date'] != null) 'birth_date': wire['birth_date'],
        if (wire['birth_city'] != null) 'birth_city': wire['birth_city'],
        if (wire['timezone'] != null) 'timezone': wire['timezone'],
        if (wire['birth_latitude'] != null)
          'birth_latitude': wire['birth_latitude'],
        if (wire['birth_longitude'] != null)
          'birth_longitude': wire['birth_longitude'],
        if (wire['birth_time_knowledge'] != null)
          'birth_time_knowledge': wire['birth_time_knowledge'],
        if (wire['birth_time'] != null) 'birth_time': wire['birth_time'],
        if (wire['selected_interest'] != null)
          'selected_interest': wire['selected_interest'],
        if (wire['reading_voice'] != null)
          'reading_voice': wire['reading_voice'],
        if (wire['reading_length'] != null)
          'reading_length': wire['reading_length'],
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

  /// Required `checkpoint` command using the backend's camel-case value.
  final OnboardingCheckpoint checkpoint;

  /// `name` is required for `profile` and omitted by other checkpoints.
  final String? name;

  /// `gender` is required for `profile` and omitted by other checkpoints.
  final Gender? gender;

  /// `sexual_orientation` is required for `profile` and otherwise omitted.
  @JsonKey(name: 'sexual_orientation')
  final SexualOrientation? sexualOrientation;

  /// ISO calendar date under `birth_date` for the `birthDate` checkpoint.
  @JsonKey(name: 'birth_date')
  final String? birthDate;

  /// Non-empty city under `birth_city` for the `birthPlace` checkpoint.
  @JsonKey(name: 'birth_city')
  final String? birthCity;

  /// IANA time-zone identifier for `birthPlace`; otherwise omitted.
  final String? timezone;

  /// Decimal-degree latitude under `birth_latitude`, paired with longitude.
  @JsonKey(name: 'birth_latitude')
  final double? birthLatitude;

  /// Decimal-degree longitude under `birth_longitude`, paired with latitude.
  @JsonKey(name: 'birth_longitude')
  final double? birthLongitude;

  /// `known` or `unknown` under `birth_time_knowledge` for its checkpoint.
  @JsonKey(name: 'birth_time_knowledge')
  final BirthTimeKnowledge? birthTimeKnowledge;

  /// Canonical `HH:mm:ss` wall-clock value under `birth_time`.
  @JsonKey(name: 'birth_time')
  final String? birthTime;

  /// One allowed MVP interest under `selected_interest` for `preferences`.
  @JsonKey(name: 'selected_interest')
  final InterpretationDomain? selectedInterest;

  /// Closed preference value under `reading_voice` for `preferences`.
  @JsonKey(name: 'reading_voice')
  final ReadingVoiceEnum? readingVoice;

  /// Closed length preference under `reading_length` for `readingLength`.
  @JsonKey(name: 'reading_length')
  final ReadingDepthEnum? readingLength;

  /// Must be true under `tos_accepted` on the final `consent` checkpoint.
  @JsonKey(name: 'tos_accepted')
  final bool? tosAccepted;

  /// Must be true under `finance_disclaimer_shown` on final `consent`.
  @JsonKey(name: 'finance_disclaimer_shown')
  final bool? financeDisclaimerShown;

  Map<String, dynamic> toJson() =>
      _$OnboardingCheckpointRequestWireToJson(this);
}
