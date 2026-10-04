import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

/// Validated input for creating a conversation and its first user message.
final class CreateConversationInput {
  /// Maximum message length accepted by the Conversation API.
  static const maxMessageLength = 500;

  /// Maximum length of a quoted passage accepted by the Conversation API.
  static const maxQuoteLength = 500;

  /// Turns a passage selected in a transit's reading into a quote the API
  /// accepts: trimmed, and cut to [maxQuoteLength] with an ellipsis when
  /// longer, never splitting a surrogate pair.
  static String quoteFromSelection(String selection) {
    final trimmed = selection.trim();
    if (trimmed.length <= maxQuoteLength) return trimmed;
    var end = maxQuoteLength - 1;
    final last = trimmed.codeUnitAt(end - 1);
    if (last >= 0xD800 && last <= 0xDBFF) end--;
    return '${trimmed.substring(0, end)}…';
  }

  /// Turns a suggested question into a message the API accepts: trimmed,
  /// and cut to [maxMessageLength] when longer, never splitting a surrogate
  /// pair. No ellipsis: the user edits it before sending.
  static String messageFromSuggestion(String suggestion) =>
      suggestion.trim().cutToLength(maxMessageLength);

  factory CreateConversationInput({
    required String clientMessageId,
    required String message,
    required String language,
    AstrologyMode mode = AstrologyMode.western,
    ReadingVoiceEnum readingVoice = ReadingVoiceEnum.beginnerFriendly,
    ReadingDepthEnum readingLength = ReadingDepthEnum.brief,
    double? currentLatitude,
    double? currentLongitude,
    ConversationTransit? transit,
    String? quote,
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
    if (quote != null && quote.trim().isEmpty) {
      throw ArgumentError.value(
        quote,
        'quote',
        'must contain at least one non-whitespace character',
      );
    }
    if (quote != null && quote.length > maxQuoteLength) {
      throw ArgumentError.value(
        quote,
        'quote',
        'must not exceed $maxQuoteLength characters',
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
      transit: transit,
      quote: quote,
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
    required this.transit,
    required this.quote,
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
  final AstrologyMode mode;

  /// Authenticated user's saved reading voice sent under `readingVoice`.
  final ReadingVoiceEnum readingVoice;

  /// Authenticated user's saved interpretation depth sent under `readingLength`.
  final ReadingDepthEnum readingLength;

  /// Optional finite current latitude in decimal degrees.
  final double? currentLatitude;

  /// Optional finite current longitude in decimal degrees.
  final double? currentLongitude;

  /// The Home transit the question is asked from, sent under `transit`.
  final ConversationTransit? transit;

  /// The passage of the transit's reading the question quotes, sent under
  /// `quote`; at most [maxQuoteLength] characters.
  final String? quote;
}
