import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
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
}
