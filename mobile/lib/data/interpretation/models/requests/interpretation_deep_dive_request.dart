import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_time_scope.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

part 'interpretation_deep_dive_request.g.dart';

/// Query model for `GET /interpretations`.
@JsonSerializable()
final class InterpretationDeepDiveRequest {
  const InterpretationDeepDiveRequest({
    required this.domain,
    required this.scope,
    required this.date,
    required this.personaId,
    this.mode,
  });

  /// Creates the current Home request: the selected [domain], a fixed daily
  /// scope, and the local device date serialized as `yyyy-MM-dd`.
  factory InterpretationDeepDiveRequest.fromUser(
    InterpretationDomain domain, {
    required UserEntity userEntity,
    DateTime? now,
  }) => InterpretationDeepDiveRequest(
    domain: domain,
    scope: InterpretationTimeScope.day,
    date: (now ?? DateTime.now()).toYYYYMMDD(),
    mode: userEntity.mode,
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

  /// Fixed current Home horizon under the `scope` query key; always `day`.
  final InterpretationTimeScope scope;

  /// Local device calendar date under the `date` query key, formatted as
  /// `yyyy-MM-dd`.
  final String date;

  /// Engine voice sent under the `personaId` query key; defaults to the
  /// digital soulmate voice when the user has no saved reading preference.
  final ConversationPersona personaId;

  /// Optional astrology system under the `mode` query key (`vedic` or
  /// `western`). When absent, the backend applies its default.
  @JsonKey(includeIfNull: false)
  final AstrologyMode? mode;

  Map<String, dynamic> toJson() => _$InterpretationDeepDiveRequestToJson(this);
}
