import 'package:json_annotation/json_annotation.dart';

/// Assistant personas accepted by the Conversation contract.
enum ConversationPersona {
  @JsonValue('digital-soulmate')
  digitalSoulmate('digital-soulmate'),

  @JsonValue('classical-jyotishi')
  classicalJyotishi('classical-jyotishi'),

  @JsonValue('practical-coach')
  practicalCoach('practical-coach'),

  @JsonValue('poetic-storyteller')
  poeticStoryteller('poetic-storyteller'),

  @JsonValue('warm-friend')
  warmFriend('warm-friend'),

  @JsonValue('beginner-friendly')
  beginnerFriendly('beginner-friendly'),

  @JsonValue('astro-mentor')
  astroMentor('astro-mentor');

  const ConversationPersona(this.wireValue);

  /// Exact hyphenated value used by the backend and local cache.
  final String wireValue;

  /// Parses a persisted wire value or rejects the corrupt cache record.
  static ConversationPersona fromWireValue(String value) {
    for (final persona in values) {
      if (persona.wireValue == value) return persona;
    }
    throw FormatException('Unknown Conversation persona: $value');
  }
}
