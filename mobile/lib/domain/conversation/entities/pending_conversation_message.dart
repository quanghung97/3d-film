import 'package:freezed_annotation/freezed_annotation.dart';

part 'pending_conversation_message.freezed.dart';

@freezed
abstract class PendingConversationMessage
    with _$PendingConversationMessage {
  const factory PendingConversationMessage({
    required String clientMessageId,
    required String content,
    required DateTime createdAt,
  }) = _PendingConversationMessage;
}