import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';

void main() {
  test('builds a seed from an accepted result without a timestamp', () {
    const result = SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-1',
      assistantMessageId: 'assistant-message-1',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );

    final seed = ConversationAcceptedSeed.fromResult(
      result: result,
      clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
      userMessage: 'A question',
    );

    expect(seed.conversationId, result.conversationId);
    expect(seed.userMessage, 'A question');
    expect(seed.latestEventSequence, 1);
  });

  test('keeps the passage the accepted question quotes', () {
    const result = SendMessageResult(
      conversationId: 'conversation-1',
      userMessageId: 'user-message-1',
      assistantMessageId: 'assistant-message-1',
      generationStatus: ConversationGenerationStatus.queued,
      latestEventSequence: 1,
    );

    final seed = ConversationAcceptedSeed.fromResult(
      result: result,
      clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
      userMessage: 'A question',
      userQuote: 'Năng lượng của Sao Hỏa',
    );

    expect(seed.userQuote, 'Năng lượng của Sao Hỏa');
  });
}
