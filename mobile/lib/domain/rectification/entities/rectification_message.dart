import 'package:freezed_annotation/freezed_annotation.dart';

part 'rectification_message.freezed.dart';

/// Who authored one [RectificationMessage] turn.
enum RectificationMessageAuthor {
  @JsonValue('assistant')
  assistant,

  @JsonValue('user')
  user,
}

/// Delivery state for a locally submitted user message.
///
/// Persisted/backend messages are always [sent].
enum MessageDeliveryStatus { sending, sent, failed }

/// One Q&A turn in a rectification session's conversation.
@freezed
abstract class RectificationMessage with _$RectificationMessage {
  const factory RectificationMessage({
    /// Stable message identifier.
    ///
    /// For persisted turns this is the backend event id.
    /// For optimistic user/assistant turns this is a stable local id.
    required String id,

    /// Plain user answer or assistant markdown content.
    required String content,

    /// Whether the user or assistant authored this turn.
    required RectificationMessageAuthor author,

    /// Turn timestamp.
    required DateTime createdAt,

    /// Whether this assistant turn is still receiving stream deltas.
    @Default(false) bool isStreaming,

    /// Delivery state of a user-authored message.
    ///
    /// Backend/persisted messages default to [sent].
    @Default(MessageDeliveryStatus.sent) MessageDeliveryStatus deliveryStatus,
  }) = _RectificationMessage;
}
