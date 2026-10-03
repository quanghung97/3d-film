import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';

import 'conversation_message_page_response.dart';
import 'conversation_settings_response.dart';
import 'conversation_transit_response.dart';

part 'conversation_detail_response.freezed.dart';
part 'conversation_detail_response.g.dart';

/// Transport representation of Conversation metadata and one message page.
@freezed
abstract class ConversationDetailResponse with _$ConversationDetailResponse {
  /// Creates a strict Conversation detail response model.
  const factory ConversationDetailResponse({
    /// Stable backend conversation identifier.
    required String id,

    /// Server-derived conversation title.
    required String title,

    /// Immutable first-turn settings.
    required ConversationSettingsResponse settings,

    /// Cursor-paginated messages.
    required ConversationMessagePageResponse messages,

    /// Timestamp of the latest persisted message.
    required DateTime lastMessageAt,

    /// Server-created Conversation timestamp.
    required DateTime createdAt,

    /// Optional last-read timestamp.
    DateTime? lastReadAt,

    /// The Home transit the conversation was started from, under `transit`;
    /// null for an ordinary conversation.
    ConversationTransitResponse? transit,
  }) = _ConversationDetailResponse;

  /// Decodes detail and fails on missing required fields/unknown nested values.
  factory ConversationDetailResponse.fromJson(Map<String, dynamic> json) =>
      _$ConversationDetailResponseFromJson(json);
}

/// Maps the transport detail to domain values used by BLoC and widgets.
extension ConversationDetailResponseMapping on ConversationDetailResponse {
  /// Converts the complete detail snapshot without leaking DTO types.
  ConversationDetail toEntity() => ConversationDetail(
    id: id,
    title: title,
    settings: settings.toEntity(),
    messages: messages.toEntity(),
    lastMessageAt: lastMessageAt,
    lastReadAt: lastReadAt,
    createdAt: createdAt,
    transit: transit?.toEntity(),
  );
}
