import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_detail_response.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_message_response.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';

void main() {
  test(
    'maps the complete detail response and preserves incomplete content',
    () {
      final detail = ConversationDetailResponse.fromJson(_detailJson());

      final entity = detail.toEntity();
      expect(entity.id, 'conversation-1');
      expect(entity.messages.messages.single.content, 'A partial **answer**');
      expect(entity.messages.messages.single.isComplete, isFalse);
      expect(
        entity.messages.messages.single.status,
        ConversationMessageStatus.failed,
      );
      expect(entity.messages.endCursor, 'cursor-1');
      expect(entity.messages.hasNextPage, isTrue);
      expect(entity.settings.currentLatitude, isNull);
      expect(entity.settings.currentLongitude, isNull);
    },
  );

  test('fails when a required message field is missing', () {
    final json = _messageJson()..remove('latestEventSequence');

    expect(
      () => ConversationMessageResponse.fromJson(json),
      throwsA(isA<Error>()),
    );
  });

  test('fails when a message role is unknown', () {
    final json = _messageJson()..['role'] = 'system';

    expect(
      () => ConversationMessageResponse.fromJson(json),
      throwsA(isA<Error>()),
    );
  });
}

Map<String, dynamic> _detailJson() => {
  'id': 'conversation-1',
  'title': 'How should I begin?',
  'settings': {
    'mode': 'western',
    'personaId': 'digital-soulmate',
    'language': 'en',
    'currentLatitude': null,
    'currentLongitude': null,
  },
  'messages': {
    'data': [_messageJson()],
    'meta': {
      'limit': 20,
      'startCursor': 'cursor-2',
      'endCursor': 'cursor-1',
      'hasNextPage': true,
      'hasPrevPage': false,
    },
  },
  'lastMessageAt': '2026-09-16T01:00:00.000Z',
  'lastReadAt': null,
  'createdAt': '2026-09-16T00:00:00.000Z',
};

Map<String, dynamic> _messageJson() => {
  'id': 'assistant-message-1',
  'role': 'assistant',
  'content': 'A partial **answer**',
  'status': 'failed',
  'isComplete': false,
  'failureCode': 'AI-001',
  'replyToMessageId': 'user-message-1',
  'clientMessageId': null,
  'createdAt': '2026-09-16T01:00:00.000Z',
  'latestEventSequence': 4,
};
