import 'package:freezed_annotation/freezed_annotation.dart';

part 'rectification_message.freezed.dart';

/// Who authored one [RectificationMessage] turn.
enum RectificationMessageAuthor { assistant, user }

/// One Q&A turn in a rectification session's conversation, matching the
/// display shape of `RectificationEventDto`
/// (`backend/src/modules/rectification/dto/rectification-session.dto.ts`) for
/// a persisted turn, plus an [isStreaming] flag for an in-flight assistant
/// reply that has no backend equivalent yet.
@freezed
abstract class RectificationMessage with _$RectificationMessage {
  const factory RectificationMessage({
    /// Stable message identifier. For a persisted turn this is the backend
    /// `RectificationEvent.id`; for an in-flight assistant reply it is a
    /// locally generated id kept stable across streaming updates.
    required String id,

    /// Plain user answer or assistant markdown content.
    required String content,

    /// Whether the user or the assistant authored this turn.
    required RectificationMessageAuthor author,

    /// Turn timestamp.
    required DateTime createdAt,

    /// Whether this assistant turn is still receiving stream deltas.
    @Default(false) bool isStreaming,
  }) = _RectificationMessage;
}
