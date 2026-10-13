import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/notification/entities/notification_action.dart';

part 'notification_action_response.freezed.dart';
part 'notification_action_response.g.dart';

@freezed
abstract class NotificationActionResponse with _$NotificationActionResponse {
  const factory NotificationActionResponse({
    /// Action schema version; this client executes version 1 only.
    required int version,

    /// Prepared destination; newer types decode to a safe no-op.
    @JsonKey(unknownEnumValue: NotificationActionType.unknown)
    required NotificationActionType type,

    /// Conversation associated with Letters; never opened on arrival.
    String? conversationId,

    /// Synastry turn to focus in its Letters inbox, when supplied.
    String? turnId,

    /// Localized, editable Dasha question; never automatically submitted.
    String? question,

    /// Frozen Home card for the detail, independent of the current Home feed.
    UpcomingTransitCardResponse? transitSnapshot,

    /// Astrology system used to prepare the snapshot and question.
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    AstrologyMode? mode,
  }) = _NotificationActionResponse;

  factory NotificationActionResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationActionResponseFromJson(json);
}

extension NotificationActionResponseMapping on NotificationActionResponse {
  NotificationAction toEntity() => NotificationAction(
    version: version,
    type: type,
    conversationId: conversationId,
    turnId: turnId,
    question: question,
    transitSnapshot: transitSnapshot?.toEntity(),
    mode: mode,
  );
}
