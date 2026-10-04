import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_detail_response.dart';
import 'package:lifelight/data/conversation/models/responses/conversation_message_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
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
  test('maps the transit a conversation was started from', () {
    final entity = ConversationDetailResponse.fromJson({
      ..._detailJson(),
      'transit': {
        'eventId': 'evt-mars-leo',
        'title': 'A changing rhythm around marriage',
        'planet': 'Mars',
        'occursAt': '2026-03-12T02:41:00.000Z',
        'description': 'Mars enters Leo.',
      },
    }).toEntity();

    final transit = entity.transit!;
    expect(transit.eventId, 'evt-mars-leo');
    expect(transit.title, 'A changing rhythm around marriage');
    expect(transit.planet, AstrologyPlanet.mars);
    expect(transit.occursAt, DateTime.utc(2026, 3, 12, 2, 41));
    expect(transit.description, 'Mars enters Leo.');
    expect(transit.astroNote, isNull);
    expect(transit.entryAt, isNull);
    expect(transit.exitAt, isNull);
  });

  test('maps the note and window echoed for an upcoming card', () {
    final transit = ConversationDetailResponse.fromJson({
      ..._detailJson(),
      'transit': {
        'eventId': 'card-mars',
        'title': 'Courage to finish what you started',
        'planet': 'Mars',
        'occursAt': '2026-03-12T02:41:00.000Z',
        'astroNote': 'Mars transits your 5th house during your Venus period.',
        'entryAt': '2026-03-01T01:00:00.000Z',
        'exitAt': '2026-04-20T18:30:00.000Z',
      },
    }).toEntity().transit!;

    expect(
      transit.astroNote,
      'Mars transits your 5th house during your Venus period.',
    );
    expect(transit.entryAt, DateTime.utc(2026, 3, 1, 1));
    expect(transit.exitAt, DateTime.utc(2026, 4, 20, 18, 30));
  });

  test('has no transit for an ordinary conversation', () {
    expect(
      ConversationDetailResponse.fromJson(_detailJson()).toEntity().transit,
      isNull,
    );
    expect(
      ConversationDetailResponse.fromJson({
        ..._detailJson(),
        'transit': null,
      }).toEntity().transit,
      isNull,
    );
  });

  test('maps the passage a user message quotes', () {
    final message = ConversationMessageResponse.fromJson({
      ..._messageJson(),
      'id': 'user-message-1',
      'role': 'user',
      'content': 'Is this a good time to start?',
      'status': 'completed',
      'isComplete': true,
      'failureCode': null,
      'replyToMessageId': null,
      'quote': 'Năng lượng của Sao Hỏa',
    }).toEntity();

    expect(message.quote, 'Năng lượng của Sao Hỏa');
    expect(
      ConversationMessageResponse.fromJson(_messageJson()).toEntity().quote,
      isNull,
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
