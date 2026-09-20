import 'conversation_message.dart';

/// Typed event emitted by the replayable Conversation SSE stream.
sealed class ConversationStreamEvent {
  const ConversationStreamEvent({
    required this.sequence,
    required this.assistantMessageId,
  });

  /// Durable per-assistant event sequence.
  final int sequence;

  /// Assistant message addressed by this event.
  final String assistantMessageId;
}

/// Non-terminal assistant status event.
final class ConversationStatusStreamEvent extends ConversationStreamEvent {
  /// Creates a queued/generating status event.
  const ConversationStatusStreamEvent({
    required super.sequence,
    required super.assistantMessageId,
    required this.status,
  });

  /// New assistant lifecycle status.
  final ConversationMessageStatus status;
}

/// Incremental markdown delta event.
final class ConversationTextDeltaStreamEvent extends ConversationStreamEvent {
  /// Creates one text delta event.
  const ConversationTextDeltaStreamEvent({
    required super.sequence,
    required super.assistantMessageId,
    required this.content,
  });

  /// Text to append exactly once after sequence validation.
  final String content;
}

/// Terminal successful assistant event.
final class ConversationDoneStreamEvent extends ConversationStreamEvent {
  /// Creates a completed event.
  const ConversationDoneStreamEvent({
    required super.sequence,
    required super.assistantMessageId,
    required this.completedAt,
  });

  /// Server completion timestamp.
  final DateTime completedAt;
}

/// Terminal incomplete assistant event.
final class ConversationErrorStreamEvent extends ConversationStreamEvent {
  /// Creates a failed event while preserving any accumulated content.
  const ConversationErrorStreamEvent({
    required super.sequence,
    required super.assistantMessageId,
    required this.code,
    required this.partial,
    required this.refunded,
  });

  /// Localizable backend failure code.
  final String code;

  /// Whether the assistant content is a partial result.
  final bool partial;

  /// Informational quota refund flag.
  final bool refunded;
}

/// Privacy-safe stream parsing/transport failure for route reconciliation.
final class ConversationStreamException implements Exception {
  /// Creates a typed stream failure without raw frame content.
  const ConversationStreamException(this.reason);

  /// Stable diagnostic category, never message content or raw SSE data.
  final String reason;

  @override
  String toString() => 'ConversationStreamException: $reason';
}
