import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_detail_response.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_message_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/conversation/entities/conversation_language.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/domain/conversation/entities/conversation_persona.dart';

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
      expect(entity.settings.mode, AstrologyMode.western);
      expect(entity.settings.personaId, ConversationPersona.digitalSoulmate);
      expect(entity.settings.language, ConversationLanguage.en);
      expect(entity.settings.currentLatitude, isNull);
      expect(entity.settings.currentLongitude, isNull);
    },
  );

  test('decodes every backend conversation settings value', () {
    const personaValues = <String, ConversationPersona>{
      'digital-soulmate': ConversationPersona.digitalSoulmate,
      'classical-jyotishi': ConversationPersona.classicalJyotishi,
      'practical-coach': ConversationPersona.practicalCoach,
      'poetic-storyteller': ConversationPersona.poeticStoryteller,
      'warm-friend': ConversationPersona.warmFriend,
      'beginner-friendly': ConversationPersona.beginnerFriendly,
      'astro-mentor': ConversationPersona.astroMentor,
    };
    const languageValues = <String, ConversationLanguage>{
      'en': ConversationLanguage.en,
      'vi': ConversationLanguage.vi,
      'es': ConversationLanguage.es,
      'zh': ConversationLanguage.zh,
      'fr': ConversationLanguage.fr,
      'de': ConversationLanguage.de,
      'pt': ConversationLanguage.pt,
      'ja': ConversationLanguage.ja,
      'ko': ConversationLanguage.ko,
      'ru': ConversationLanguage.ru,
      'it': ConversationLanguage.it,
      'ar': ConversationLanguage.ar,
      'hi': ConversationLanguage.hi,
      'th': ConversationLanguage.th,
      'id': ConversationLanguage.id,
      'nl': ConversationLanguage.nl,
      'pl': ConversationLanguage.pl,
      'tr': ConversationLanguage.tr,
    };

    for (final mode in const {
      'western': AstrologyMode.western,
      'vedic': AstrologyMode.vedic,
    }.entries) {
      final json = _detailJson();
      (json['settings'] as Map<String, dynamic>)['mode'] = mode.key;
      expect(
        ConversationDetailResponse.fromJson(json).settings.mode,
        mode.value,
      );
    }
    for (final persona in personaValues.entries) {
      final json = _detailJson();
      (json['settings'] as Map<String, dynamic>)['personaId'] = persona.key;
      expect(
        ConversationDetailResponse.fromJson(json).settings.personaId,
        persona.value,
      );
    }
    for (final language in languageValues.entries) {
      final json = _detailJson();
      (json['settings'] as Map<String, dynamic>)['language'] = language.key;
      expect(
        ConversationDetailResponse.fromJson(json).settings.language,
        language.value,
      );
    }
  });

  for (final field in const ['mode', 'personaId', 'language']) {
    test('fails fast when conversation settings $field is unknown', () {
      final json = _detailJson();
      (json['settings'] as Map<String, dynamic>)[field] = 'future-value';

      expect(
        () => ConversationDetailResponse.fromJson(json),
        throwsA(isA<Error>()),
      );
    });
  }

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

  test('fails fast when a message status is unknown', () {
    final json = _messageJson()..['status'] = 'paused';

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
