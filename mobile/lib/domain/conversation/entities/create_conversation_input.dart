import 'package:json_annotation/json_annotation.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';

/// Astrology calculation system used for the first conversation turn.
enum ConversationMode {
  /// Tropical/Western astrology calculations.
  @JsonValue('western')
  western,

  /// Vedic astrology calculations.
  @JsonValue('vedic')
  vedic,
}

/// Validated input for creating a conversation and its first user message.
final class CreateConversationInput {
  /// Maximum message length accepted by the Conversation API.
  static const maxMessageLength = 500;

  factory CreateConversationInput({
    required String clientMessageId,
    required String message,
    required String language,
    ConversationMode mode = ConversationMode.western,
    ReadingVoiceEnum readingVoice = ReadingVoiceEnum.beginnerFriendly,
    ReadingDepthEnum readingLength = ReadingDepthEnum.brief,
    double? currentLatitude,
    double? currentLongitude,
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
    if (language.trim().isEmpty) {
      throw ArgumentError.value(
        language,
        'language',
        'must contain at least one non-whitespace character',
      );
    }
    if ((currentLatitude == null) != (currentLongitude == null)) {
      throw ArgumentError.value(
        currentLatitude ?? currentLongitude,
        'currentLatitude/currentLongitude',
        'must be supplied together',
      );
    }
    if (currentLatitude != null && !currentLatitude.isFinite) {
      throw ArgumentError.value(
        currentLatitude,
        'currentLatitude',
        'must be finite',
      );
    }
    if (currentLongitude != null && !currentLongitude.isFinite) {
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
      mode: mode,
      readingVoice: readingVoice,
      readingLength: readingLength,
      currentLatitude: currentLatitude,
      currentLongitude: currentLongitude,
    );
  }

  const CreateConversationInput._({
    required this.clientMessageId,
    required this.message,
    required this.language,
    required this.mode,
    required this.readingVoice,
    required this.readingLength,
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

  /// Required astrology system sent under the `mode` wire key.
  final ConversationMode mode;

  /// Authenticated user's saved reading voice sent under `readingVoice`.
  final ReadingVoiceEnum readingVoice;

  /// Authenticated user's saved interpretation depth sent under `readingLength`.
  final ReadingDepthEnum readingLength;

  /// Optional finite current latitude in decimal degrees.
  final double? currentLatitude;

  /// Optional finite current longitude in decimal degrees.
  final double? currentLongitude;
}
