import 'entities/conversation_page.dart';
import 'entities/conversation_detail.dart';
import 'entities/conversation_stream_event.dart';
import 'entities/create_conversation_input.dart';
import 'entities/send_message_input.dart';
import 'entities/send_message_result.dart';

/// Domain operations currently supported by the Conversation data slice.
abstract interface class IConversationRepository {
  /// Default number of conversation summaries requested by a page.
  static const defaultPageSize = 20;

  /// Lists the authenticated user's conversations after an optional cursor.
  Future<ConversationPage> getConversations({
    String? after,
    int limit = defaultPageSize,
  });

  /// Whether the authenticated user has any unread latest completed reply.
  Future<bool> hasUnreadReplies();

  /// Creates a conversation and queues its first user message.
  Future<SendMessageResult> createConversation(CreateConversationInput input);

  /// Reads one Conversation detail page using an optional older-page cursor.
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = defaultPageSize,
  });

  /// Queues a follow-up message in an existing idle Conversation.
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  );

  /// Re-runs the failed generation that answers [userMessageId].
  ///
  /// Keyed by the user message: a failed assistant reply is withheld from the
  /// detail payload, so its id is never known to this client.
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  );

  /// Opens one cold, cancellable replayable assistant stream.
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  });

  /// Acknowledges that the completed [assistantMessageId] was rendered in the
  /// visible Conversation. The server advances the read marker to that result
  /// only, so a late acknowledgement cannot read a newer one.
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  );

  /// Reports one completed or failed assistant message.
  Future<void> reportMessage(String assistantMessageId, String reason);
}
