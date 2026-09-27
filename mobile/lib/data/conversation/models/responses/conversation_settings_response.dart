import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';

part 'conversation_settings_response.freezed.dart';
part 'conversation_settings_response.g.dart';

/// Immutable first-turn settings returned within Conversation detail.
@freezed
abstract class ConversationSettingsResponse
    with _$ConversationSettingsResponse {
  /// Creates a strict settings response model.
  const factory ConversationSettingsResponse({
    /// Server-owned conversation mode; unknown values fail fast.
    required AstrologyMode mode,

    /// Server-owned assistant persona identifier; unknown values fail fast.
    required ConversationPersona personaId,

    /// Language selected for the first turn; unsupported values fail fast.
    required ConversationLanguage language,

    /// Optional first-turn latitude.
    double? currentLatitude,

    /// Optional first-turn longitude.
    double? currentLongitude,
  }) = _ConversationSettingsResponse;

  /// Decodes settings and fails on missing required fields.
  factory ConversationSettingsResponse.fromJson(Map<String, dynamic> json) =>
      _$ConversationSettingsResponseFromJson(json);
}

/// Maps transport settings to the domain settings value.
extension ConversationSettingsResponseMapping on ConversationSettingsResponse {
  /// Converts this response without exposing DTO details.
  ConversationSettings toEntity() => ConversationSettings(
    mode: mode,
    personaId: personaId,
    language: language,
    currentLatitude: currentLatitude,
    currentLongitude: currentLongitude,
  );
}
