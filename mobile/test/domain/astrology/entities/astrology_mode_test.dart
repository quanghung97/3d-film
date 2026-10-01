import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/data/conversation/models/requests/create_conversation_request.dart';
import 'package:lifelight/data/synastry/models/requests/create_synastry_turn_request.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';

void main() {
  test('one astrology mode instance crosses Conversation and Synastry', () {
    for (final mode in AstrologyMode.values) {
      final conversation = CreateConversationInput(
        clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
        message: 'Tell me about my chart',
        language: 'en',
        mode: mode,
      );
      final synastry = CreateSynastryTurnRequest(
        profileId: 'partner-id',
        relationshipIntent: SynastryRelationshipIntent.love,
        astrologyMode: mode,
        dashaWindowPreset: SynastryWindowPreset.threeYears,
        readingVoice: ReadingVoiceEnum.beginnerFriendly,
      );

      expect(conversation.mode, same(mode));
      expect(synastry.astrologyMode, same(mode));
      expect(
        CreateConversationRequest.fromInput(conversation).toJson()['mode'],
        mode.name,
      );
      expect(synastry.toJson()['astrologyMode'], mode.name);
    }
  });

  test(
    'western is the default calculation mode, not a visual-mode conversion',
    () {
      final conversation = CreateConversationInput(
        clientMessageId: '550e8400-e29b-41d4-a716-446655440000',
        message: 'A question',
        language: 'en',
      );
      expect(conversation.mode, AstrologyMode.western);
    },
  );
}
