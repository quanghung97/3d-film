import 'interpretation.dart';

/// Typed event emitted by the life-map interpretation SSE stream.
sealed class InterpretationStreamEvent {
  const InterpretationStreamEvent({required this.sequence});

  /// Monotonic SSE event sequence for this interpretation request.
  final int sequence;
}

/// Incremental interpretation Markdown content.
final class InterpretationTextDeltaStreamEvent
    extends InterpretationStreamEvent {
  /// Creates one interpretation text delta.
  const InterpretationTextDeltaStreamEvent({
    required super.sequence,
    required this.content,
  });

  /// Text to append to the current interpretation buffer.
  final String content;
}

/// Terminal successful interpretation event.
final class InterpretationDoneStreamEvent extends InterpretationStreamEvent {
  /// Creates a completed interpretation event.
  const InterpretationDoneStreamEvent({
    required super.sequence,
    required this.interpretation,
  });

  /// Complete interpretation returned after persistence/cache resolution.
  final Interpretation interpretation;
}

/// Terminal interpretation failure event.
final class InterpretationErrorStreamEvent extends InterpretationStreamEvent {
  /// Creates a failed interpretation event.
  const InterpretationErrorStreamEvent({
    required super.sequence,
    required this.code,
  });

  /// Machine-readable backend error code.
  final String code;
}

/// Privacy-safe interpretation SSE transport/parser failure.
final class InterpretationStreamException implements Exception {
  /// Creates a typed stream failure without raw frame content.
  const InterpretationStreamException(this.reason);

  /// Stable diagnostic category for transport or framing failures.
  final String reason;

  @override
  String toString() => 'InterpretationStreamException: $reason';
}
