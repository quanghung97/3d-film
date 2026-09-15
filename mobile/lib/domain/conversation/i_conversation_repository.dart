import 'entities/conversation_page.dart';
import 'entities/create_conversation_input.dart';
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

  /// Creates a conversation and queues its first user message.
  Future<SendMessageResult> createConversation(CreateConversationInput input);
}
