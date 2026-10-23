import 'package:lifelight/domain/conversation/entities/conversation_detail.dart';
import 'package:lifelight/domain/conversation/entities/conversation_stream_event.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';

/// Unused realtime operations for tests that exercise list/compose only.
mixin ConversationRepositoryTestStubs {
  /// Defaults unrelated consumers to an empty/read conversation history.
  Future<bool> hasUnreadReplies() async => false;

  /// Fails loudly if a test unexpectedly requests detail.
  Future<ConversationDetail> getConversation(
    String conversationId, {
    String? after,
    int limit = 20,
  }) => throw UnimplementedError();

  /// Fails loudly if a test unexpectedly sends a follow-up.
  Future<SendMessageResult> sendMessage(
    String conversationId,
    SendMessageInput input,
  ) => throw UnimplementedError();

  /// Fails loudly if a test unexpectedly opens SSE.
  Stream<ConversationStreamEvent> streamMessage(
    String assistantMessageId, {
    required int after,
  }) => throw UnimplementedError();

  /// Fails loudly if a test unexpectedly marks a Conversation as read.
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) => throw UnimplementedError();

  /// Fails loudly if a test unexpectedly reports a message.
  Future<void> reportMessage(String assistantMessageId, String reason) =>
      throw UnimplementedError();

  /// Fails loudly if a test unexpectedly re-runs a failed generation.
  Future<SendMessageResult> retryGeneration(
    String conversationId,
    String userMessageId,
  ) => throw UnimplementedError();
}
