import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:astara/domain/auth/entities/access_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';

part 'user_local.g.dart';

/// On-device cached shape of [UserEntity], persisted as JSON via
/// [SecureStore] so cold start can resolve the current user without a
/// network round-trip.
@JsonSerializable(fieldRename: FieldRename.snake)
class UserLocal {
  UserLocal({
    required this.id,
    @JsonKey(defaultValue: false) this.isNewUser = false,
    @JsonKey(defaultValue: false) this.hasCompletedOnboarding = false,
    @JsonKey(defaultValue: 'en') this.language = 'en',
    this.mode,
    this.timezone,
    this.accessMode,
    this.email,
    this.name,
    this.nameSource,
    this.avatarUrl,
    this.gender,
    this.birthDate,
    this.birthCity,
    this.birthTimezone,
    this.birthLatitude,
    this.birthLongitude,
    this.birthTimeKnowledge,
    this.birthHour,
    this.birthMinute,
    this.interests,
    this.readingVoice,
    this.readingLength,
    @JsonKey(defaultValue: false) this.isPro = false,
    this.hasJournalPin,
    this.hasVerifiedChart,
    @JsonKey(defaultValue: false) this.consentAccepted = false,
    this.profileSubmittedAt,
    this.lastSubmittedCheckpoint,
    this.nextRequiredCheckpoint,
  });

  factory UserLocal.fromJson(Map<String, dynamic> json) =>
      _$UserLocalFromJson(json);

  factory UserLocal.fromEntity(UserEntity entity) => UserLocal(
    id: entity.id,
    isNewUser: entity.isNewUser,
    hasCompletedOnboarding: entity.hasCompletedOnboarding,
    language: entity.language,
    mode: entity.mode,
    timezone: entity.timezone,
    accessMode: entity.accessMode,
    email: entity.email,
    name: entity.name,
    nameSource: entity.nameSource,
    avatarUrl: entity.avatarUrl,
    gender: entity.gender,
    birthDate: entity.birthDate,
    birthCity: entity.birthCity,
    birthTimezone: entity.birthTimezone,
    birthLatitude: entity.birthLatitude,
    birthLongitude: entity.birthLongitude,
    birthTimeKnowledge: entity.birthTimeKnowledge,
    birthHour: entity.birthHour,
    birthMinute: entity.birthMinute,
    interests: entity.interests,
    readingVoice: entity.readingVoice,
    readingLength: entity.readingLength,
    isPro: entity.plan == PaymentPlan.pro,
    hasJournalPin: entity.hasJournalPin,
    hasVerifiedChart: entity.hasVerifiedChart,
    consentAccepted: entity.consentAccepted,
    profileSubmittedAt: entity.profileSubmittedAt,
    lastSubmittedCheckpoint: entity.lastSubmittedCheckpoint,
    nextRequiredCheckpoint: entity.nextRequiredCheckpoint,
  );

  final String id;
  final bool isNewUser;
  final bool hasCompletedOnboarding;
  final String language;

  /// Saved chart calculation system; absent legacy snapshots retain the
  /// domain's Western fallback rather than inventing a persisted preference.
  final AstrologyMode? mode;

  /// Cached account notification IANA zone; absent legacy values remain null
  /// rather than borrowing the birthplace zone or fabricating UTC.
  final String? timezone;

  /// Cached entry mode using the same `journal`/`life_map` wire values as the API.
  final AccessMode? accessMode;
  final String? email;
  final String? name;
  final UserNameSource? nameSource;
  final String? avatarUrl;
  final Gender? gender;
  final DateTime? birthDate;
  final String? birthCity;
  final String? birthTimezone;
  final double? birthLatitude;
  final double? birthLongitude;
  final BirthTimeKnowledge? birthTimeKnowledge;
  final int? birthHour;
  final int? birthMinute;
  final List<InterpretationDomain>? interests;
  final ReadingVoiceEnum? readingVoice;
  final ReadingDepthEnum? readingLength;
  final bool isPro;
  final bool? hasJournalPin;
  final bool? hasVerifiedChart;
  final bool consentAccepted;
  final DateTime? profileSubmittedAt;
  final OnboardingCheckpoint? lastSubmittedCheckpoint;
  final OnboardingCheckpoint? nextRequiredCheckpoint;

  Map<String, dynamic> toJson() => _$UserLocalToJson(this);

  UserEntity toEntity() => UserEntity(
    id: id,
    isNewUser: isNewUser,
    hasCompletedOnboarding: hasCompletedOnboarding,
    language: language,
    mode: mode,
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
    consentAccepted: consentAccepted,
    profileSubmittedAt: profileSubmittedAt,
    lastSubmittedCheckpoint: lastSubmittedCheckpoint,
    nextRequiredCheckpoint: nextRequiredCheckpoint,
  );
}
