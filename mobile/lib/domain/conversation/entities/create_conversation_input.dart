/// Validated input for creating a conversation and its first user message.
final class CreateConversationInput {
  factory CreateConversationInput({
    required String clientMessageId,
    required String message,
    required String language,
    required double currentLatitude,
    required double currentLongitude,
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
    if (language.trim().isEmpty) {
      throw ArgumentError.value(
        language,
        'language',
        'must contain at least one non-whitespace character',
      );
    }
    if (!currentLatitude.isFinite) {
      throw ArgumentError.value(
        currentLatitude,
        'currentLatitude',
        'must be finite',
      );
    }
    if (!currentLongitude.isFinite) {
      throw ArgumentError.value(
        currentLongitude,
        'currentLongitude',
        'must be finite',
      );
    }
    return CreateConversationInput._(
      clientMessageId: clientMessageId,
      message: message,
      language: language,
      currentLatitude: currentLatitude,
      currentLongitude: currentLongitude,
    );
  }

  const CreateConversationInput._({
    required this.clientMessageId,
    required this.message,
    required this.language,
    required this.currentLatitude,
    required this.currentLongitude,
  });

  static final _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  /// Client-generated UUID used for idempotency under `clientMessageId`.
  final String clientMessageId;

  /// Non-blank user-authored content sent under the `message` wire key.
  final String message;

  /// Required language code sent under the `language` wire key.
  final String language;

  /// Finite current latitude in decimal degrees sent under `currentLatitude`.
  final double currentLatitude;

  /// Finite current longitude in decimal degrees sent under `currentLongitude`.
  final double currentLongitude;
}
