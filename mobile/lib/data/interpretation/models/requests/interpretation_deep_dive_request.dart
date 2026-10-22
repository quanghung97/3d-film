import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

part 'interpretation_deep_dive_request.g.dart';

/// Query model for `GET /interpretations`.
@JsonSerializable()
final class InterpretationDeepDiveRequest {
  const InterpretationDeepDiveRequest({
    required this.domain,
    required this.personaId,
    this.scope,
    this.date,
    this.mode,
    this.language,
  });

  /// Creates an unscoped Chart reading request for [domain]. The backend reuses
  /// the user's original stored topic content; mode, persona, and language
  /// apply to its first generation.
  factory InterpretationDeepDiveRequest.fromUser(
    InterpretationDomain domain, {
    required UserEntity userEntity,
    ConversationLanguage? language,
  }) => InterpretationDeepDiveRequest(
    domain: domain,
    mode: userEntity.mode,
    language: language,
    personaId: switch (userEntity.readingVoice) {
      ReadingVoiceEnum.digitalSoulmate ||
      null => ConversationPersona.digitalSoulmate,
      ReadingVoiceEnum.warmFriend => ConversationPersona.warmFriend,
      ReadingVoiceEnum.practicalCoach => ConversationPersona.practicalCoach,
      ReadingVoiceEnum.classicJyotishi => ConversationPersona.classicalJyotishi,
      ReadingVoiceEnum.poeticStoryteller =>
        ConversationPersona.poeticStoryteller,
      ReadingVoiceEnum.beginnerFriendly => ConversationPersona.beginnerFriendly,
    },
  );

  /// Requested interpretation topic under the `domain` query key.
  final InterpretationDomain domain;

  /// Optional legacy horizon under `scope`; omitted with date for an
  /// unscoped reading that reuses the user's original stored topic content.
  @JsonKey(includeIfNull: false)
  final InterpretationTimeScope? scope;

  /// Optional legacy date under `date`, as `yyyy-MM-dd`. Chart requests omit
  /// it so another device calendar day does not select another reading.
  @JsonKey(includeIfNull: false)
  final String? date;

  /// Engine voice sent under the `personaId` query key; defaults to the
  /// digital soulmate voice when the user has no saved reading preference.
  /// For an unscoped topic, this applies only to its first generation.
  final ConversationPersona personaId;

  /// Optional astrology system under the `mode` query key (`vedic` or
  /// `western`). When absent, the backend applies its default.
  /// For an unscoped topic, this applies only to its first generation.
  @JsonKey(includeIfNull: false)
  final AstrologyMode? mode;

  /// Optional engine-supported ISO content language under `language` (including
  /// `en` and `vi`), overriding the saved account language. Omitted when null,
  /// allowing the backend to use the account language for legacy callers.
  /// For an unscoped topic, this applies only to its first generation.
  @JsonKey(includeIfNull: false)
  final ConversationLanguage? language;

  Map<String, dynamic> toJson() => _$InterpretationDeepDiveRequestToJson(this);
}
