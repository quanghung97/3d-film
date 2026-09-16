/// Validated input for a follow-up Conversation message.
final class SendMessageInput {
  /// Creates a follow-up input with a stable idempotency key.
  factory SendMessageInput({
    required String clientMessageId,
    required String message,
  }) {
    if (!_uuidPattern.hasMatch(clientMessageId)) {
      throw ArgumentError.value(
        clientMessageId,
        'clientMessageId',
        'must be a UUID',
      );
    }
    if (message.trim().isEmpty) {
      throw ArgumentError.value(
        message,
        'message',
        'must contain at least one non-whitespace character',
      );
    }
    if (message.length > maxMessageLength) {
      throw ArgumentError.value(
        message,
        'message',
        'must not exceed $maxMessageLength characters',
      );
    }
    return SendMessageInput._(
      clientMessageId: clientMessageId,
      message: message,
    );
  }

  const SendMessageInput._({
    required this.clientMessageId,
    required this.message,
  });

  /// Maximum message length accepted by the Conversation API.
  static const maxMessageLength = 500;

  static final _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  /// Client-generated UUID used for idempotency.
  final String clientMessageId;

  /// Non-blank follow-up content sent under the `message` wire key.
  final String message;
}
