import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';

import 'conversation_message_page.dart';

part 'conversation_detail.freezed.dart';

/// Immutable settings snapshotted when a Conversation was created.
@freezed
abstract class ConversationSettings with _$ConversationSettings {
  /// Creates Conversation settings returned by the backend.
  const factory ConversationSettings({
    /// Server-owned astrology mode.
    required AstrologyMode mode,

    /// Server-owned assistant persona identifier.
    required ConversationPersona personaId,

    /// Language selected for the first turn.
    required ConversationLanguage language,

    /// Optional first-turn latitude.
    double? currentLatitude,

    /// Optional first-turn longitude.
    double? currentLongitude,
  }) = _ConversationSettings;
}

/// Conversation metadata together with one chronological message page.
@freezed
abstract class ConversationDetail with _$ConversationDetail {
  /// Creates a Conversation detail snapshot.
  const factory ConversationDetail({
    /// Stable backend conversation identifier.
    required String id,

    /// Server-derived title, normally based on the first user message.
    required String title,

    /// Immutable context used by the backend generation worker.
    required ConversationSettings settings,

    /// Chronological page of messages returned by the backend.
    required ConversationMessagePage messages,

    /// Timestamp of the latest persisted message.
    required DateTime lastMessageAt,

    /// Server-created Conversation timestamp.
    required DateTime createdAt,

    /// Timestamp at which the user last viewed the Conversation.
    DateTime? lastReadAt,

    /// The Home transit the conversation was started from, if any.
    ConversationTransit? transit,
  }) = _ConversationDetail;
}
