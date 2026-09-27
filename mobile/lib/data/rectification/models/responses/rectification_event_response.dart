import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';

part 'rectification_event_response.freezed.dart';
part 'rectification_event_response.g.dart';

/// Wire shape of one persisted turn in `RectificationEventDto`
/// (`backend/src/modules/rectification/dto/rectification-session.dto.ts`).
///
/// `eventDate` is intentionally not modelled — it is the underlying
/// life-event date, not the turn timestamp.
@freezed
abstract class RectificationEventResponse with _$RectificationEventResponse {
  const factory RectificationEventResponse({
    /// Backend `RectificationEvent.id`.
    required String id,

    /// Plain user answer or assistant markdown content, under the
    /// `eventText` wire key.
    @JsonKey(name: 'eventText') required String content,

    /// Turn timestamp under `createdAt`.
    required DateTime createdAt,

    /// Who authored this turn, under `author`. Backend field added by the
    /// A2 change; absent on rows written before it ships, so this defaults
    /// to [RectificationMessageAuthor.user]. Unknown values fail fast rather
    /// than silently changing who authored a persisted turn.
    @Default(RectificationMessageAuthor.user) RectificationMessageAuthor author,
  }) = _RectificationEventResponse;

  factory RectificationEventResponse.fromJson(Map<String, dynamic> json) =>
      _$RectificationEventResponseFromJson(json);
}

extension RectificationEventResponseMapping on RectificationEventResponse {
  RectificationMessage toEntity() => RectificationMessage(
    id: id,
    content: content,
    author: author,
    createdAt: createdAt,
  );
}
