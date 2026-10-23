import 'package:freezed_annotation/freezed_annotation.dart';

part 'conversation_unread_status_response.freezed.dart';
part 'conversation_unread_status_response.g.dart';

/// Current authenticated user's aggregate unread completed-reply status.
@freezed
abstract class ConversationUnreadStatusResponse
    with _$ConversationUnreadStatusResponse {
  const factory ConversationUnreadStatusResponse({
    /// Whether any conversation's latest eligible completed reply is unread.
    /// Required and non-null; false includes empty and fully read histories.
    required bool hasUnreadReply,
  }) = _ConversationUnreadStatusResponse;

  factory ConversationUnreadStatusResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$ConversationUnreadStatusResponseFromJson(json);
}
