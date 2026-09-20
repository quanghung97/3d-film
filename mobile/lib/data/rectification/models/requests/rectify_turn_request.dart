import 'package:json_annotation/json_annotation.dart';

part 'rectify_turn_request.g.dart';

/// JSON body for `POST /rectification/sessions`, the one SSE-streamed
/// endpoint the backend reuses for both the first turn and every follow-up
/// answer (`RectifyTurnDto`).
///
/// `forbidNonWhitelisted: true` on the backend DTO makes any extra key a
/// 400, so this uses `includeIfNull: false` to omit absent fields rather
/// than sending them as null. `mode` and `language` are intentionally never
/// modelled: `mode` is defaulted server-side from the user's
/// `conversationMode`, and the backend resolves `language` from the
/// `Accept-Language` header that `AcceptLanguageInterceptor` already sets on
/// every main-Dio request (it takes precedence over the stored
/// `user.language`, which has no write endpoint and therefore goes stale).
@JsonSerializable(includeIfNull: false)
class RectifyTurnRequest {
  const RectifyTurnRequest({
    this.sessionId,
    this.message,
    this.knownTime,
    this.estimatedWindow,
    this.birthLatitude,
    this.birthLongitude,
  });

  /// Existing backend session id under `sessionId`; present only on a
  /// follow-up turn ([message] non-null), absent on the first turn.
  final String? sessionId;

  /// The user's answer text under `message`; present only on a follow-up
  /// turn, paired with [sessionId].
  final String? message;

  /// Case A (known-but-unverified birth time), "HH:MM" local, under
  /// `knownTime`; first-turn only, mutually exclusive with
  /// [estimatedWindow].
  final String? knownTime;

  /// Case B/C (estimated or unknown birth time) local "HH:MM" bounds
  /// `{start, end}` under `estimatedWindow`; first-turn only, mutually
  /// exclusive with [knownTime].
  final Map<String, String>? estimatedWindow;

  /// Cached birthplace latitude in decimal degrees under the snake_case
  /// `birth_latitude` wire key (the rest of the body is camelCase);
  /// first-turn only, sent only when [birthLongitude] is also non-null.
  @JsonKey(name: 'birth_latitude')
  final double? birthLatitude;

  /// Cached birthplace longitude in decimal degrees under the snake_case
  /// `birth_longitude` wire key; first-turn only, sent only when
  /// [birthLatitude] is also non-null.
  @JsonKey(name: 'birth_longitude')
  final double? birthLongitude;

  Map<String, dynamic> toJson() => _$RectifyTurnRequestToJson(this);
}
