import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';

void main() {
  test('serializes every create-conversation field under its wire key', () {
    final input = CreateConversationInput(
      clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
      message: 'What should I focus on next?',
      language: 'en',
      mode: AstrologyMode.vedic,
      readingVoice: ReadingVoiceEnum.warmFriend,
      readingLength: ReadingDepthEnum.deep,
      currentLatitude: 10.8231,
      currentLongitude: 106.6297,
    );

    final request = CreateConversationRequest.fromInput(input);

    expect(request.toJson(), {
      'clientMessageId': '550e8400-e29b-41d4-a716-446655440000',
      'message': 'What should I focus on next?',
      'language': 'en',
      'mode': 'vedic',
      'readingVoice': 'warm_friend',
      'readingLength': 'deep',
      'currentLatitude': 10.8231,
      'currentLongitude': 106.6297,
    });
  });

  test('omits absent coordinates instead of sending null fields', () {
    final input = CreateConversationInput(
      clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
      message: 'Send without location',
      language: 'en',
    );

    expect(input.currentLatitude, isNull);
    expect(input.currentLongitude, isNull);
    expect(CreateConversationRequest.fromInput(input).toJson(), {
      'clientMessageId': '550e8400-e29b-41d4-a716-446655440000',
      'message': 'Send without location',
      'language': 'en',
      'mode': 'western',
      'readingVoice': 'beginner_friendly',
      'readingLength': 'brief',
    });
  });

  test('sends the transit and the quote when asked from a transit', () {
    final input = CreateConversationInput(
      clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
      message: 'Is this a good time to start?',
      language: 'vi',
      transit: ConversationTransit(
        eventId: 'evt-mars-leo',
        title: 'A changing rhythm around marriage',
        planet: AstrologyPlanet.mars,
        occursAt: DateTime.utc(2026, 3, 12, 2, 41),
        description: 'Mars enters Leo.',
      ),
      quote: 'Năng lượng của Sao Hỏa',
    );

    final json = CreateConversationRequest.fromInput(input).toJson();

    expect(json['transit'], {
      'eventId': 'evt-mars-leo',
      'title': 'A changing rhythm around marriage',
      'planet': 'Mars',
      'occursAt': '2026-03-12T02:41:00.000Z',
      'description': 'Mars enters Leo.',
    });
    expect(json['quote'], 'Năng lượng của Sao Hỏa');
  });

  test('sends a transit occurrence in UTC, whatever the device zone', () {
    final local = DateTime(2026, 3, 12, 9, 41);
    final input = CreateConversationInput(
      clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
      message: 'Is this a good time to start?',
      language: 'en',
      transit: ConversationTransit(
        eventId: 'evt-mars-leo',
        title: 'Mars in Leo',
        planet: AstrologyPlanet.mars,
        occursAt: local,
      ),
    );

    final transit =
        CreateConversationRequest.fromInput(input).toJson()['transit']
            as Map<String, dynamic>;

    expect(transit['occursAt'], local.toUtc().toIso8601String());
    expect(transit.containsKey('description'), isFalse);
  });
}
