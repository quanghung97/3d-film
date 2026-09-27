import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_summary_response.dart';
import 'package:lifelight/data/conversation/models/responses/send_message_result_response.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';

void main() {
  test('maps the conversation summary wire contract to its domain entity', () {
    final response = ConversationSummaryResponse.fromJson({
      'id': 'conversation-1',
      'title': 'Morning guidance',
      'latestMessagePreview': 'Focus on one clear next step.',
      'latestGenerationStatus': 'completed',
      'hasUnreadReply': true,
      'lastMessageAt': '2026-09-14T09:30:00.000Z',
      'createdAt': '2026-09-14T09:00:00.000Z',
    });

    final entity = response.toEntity();

    expect(entity.id, 'conversation-1');
    expect(entity.title, 'Morning guidance');
    expect(entity.latestMessagePreview, 'Focus on one clear next step.');
    expect(
      entity.latestGenerationStatus,
      ConversationGenerationStatus.completed,
    );
    expect(entity.hasUnreadReply, isTrue);
    expect(entity.lastMessageAt, DateTime.utc(2026, 9, 14, 9, 30));
    expect(entity.createdAt, DateTime.utc(2026, 9, 14, 9));
    expect(response.toJson()['latestGenerationStatus'], 'completed');
  });

  test('maps an accepted conversation create result', () {
    final response = SendMessageResultResponse.fromJson({
      'conversationId': 'conversation-1',
      'userMessageId': 'message-user-1',
      'assistantMessageId': 'message-assistant-1',
      'generationStatus': 'queued',
      'latestEventSequence': 1,
    });

    final entity = response.toEntity();

    expect(entity.conversationId, 'conversation-1');
    expect(entity.userMessageId, 'message-user-1');
    expect(entity.assistantMessageId, 'message-assistant-1');
    expect(entity.generationStatus, ConversationGenerationStatus.queued);
    expect(entity.latestEventSequence, 1);
    expect(response.toJson()['generationStatus'], 'queued');
  });

  test(
    'fails fast for unknown generation state in list and create responses',
    () {
      expect(
        () => ConversationSummaryResponse.fromJson({
          'id': 'conversation-1',
          'title': 'Morning guidance',
          'latestMessagePreview': 'Preview',
          'latestGenerationStatus': 'paused',
          'hasUnreadReply': false,
          'lastMessageAt': '2026-09-14T09:30:00.000Z',
          'createdAt': '2026-09-14T09:00:00.000Z',
        }),
        throwsA(isA<Error>()),
      );
      expect(
        () => SendMessageResultResponse.fromJson({
          'conversationId': 'conversation-1',
          'userMessageId': 'message-user-1',
          'assistantMessageId': 'message-assistant-1',
          'generationStatus': 'paused',
          'latestEventSequence': 1,
        }),
        throwsA(isA<Error>()),
      );
    },
  );
}
