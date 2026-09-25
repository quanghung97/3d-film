/// Typed event emitted by the replayable Synastry reading SSE stream.
///
/// Mirrors `ConversationStreamEvent`'s shape, minus a status variant: a
/// Synastry turn's lifecycle is polled through `getTurn`, and the stream only
/// ever opens for a turn already answered and opened.
sealed class SynastryStreamEvent {
  const SynastryStreamEvent({required this.sequence, required this.turnId});

  /// Durable per-turn event sequence, and the resume cursor.
  final int sequence;

  /// Turn addressed by this event.
  final String turnId;
}

/// Incremental markdown delta of the reading narrative.
final class SynastryTextDeltaStreamEvent extends SynastryStreamEvent {
  const SynastryTextDeltaStreamEvent({
    required super.sequence,
    required super.turnId,
    required this.content,
  });

  /// Text to append exactly once after sequence validation.
  final String content;
}

/// Terminal event: the narrative is complete.
final class SynastryDoneStreamEvent extends SynastryStreamEvent {
  const SynastryDoneStreamEvent({
    required super.sequence,
    required super.turnId,
  });
}

/// Terminal event: generation failed, preserving any accumulated content.
final class SynastryErrorStreamEvent extends SynastryStreamEvent {
  const SynastryErrorStreamEvent({
    required super.sequence,
    required super.turnId,
    required this.code,
  });

  /// Server error code. Never carries reading content.
  final String code;
}

/// Raised when the stream's framing, ordering, or payload is not usable.
final class SynastryStreamException implements Exception {
  const SynastryStreamException(this.message);

  final String message;

  @override
  String toString() => 'SynastryStreamException: $message';
}
