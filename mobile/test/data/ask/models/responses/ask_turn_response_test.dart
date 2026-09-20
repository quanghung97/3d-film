import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/ask/models/responses/ask_turn_response.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';

void main() {
  test('maps the Ask turn wire contract to its domain entity', () {
    final response = AskTurnResponse.fromJson({
      'id': 'turn-1',
      'sessionId': 'session-1',
      'question': 'What should I focus on?',
      'answer': 'Focus on steady work.',
      'status': 'answered',
      'mode': 'vedic',
      'envelopeOpenedAt': '2026-09-14T09:00:00.000Z',
      'answeredAt': '2026-09-14T08:30:00.000Z',
      'createdAt': '2026-09-14T08:00:00.000Z',
    });

    final entity = response.toEntity();

    expect(entity.id, 'turn-1');
    expect(entity.sessionId, 'session-1');
    expect(entity.question, 'What should I focus on?');
    expect(entity.answer, 'Focus on steady work.');
    expect(entity.status, AskTurnStatus.answered);
    expect(entity.mode, AskMode.vedic);
    expect(entity.envelopeOpenedAt, DateTime.utc(2026, 9, 14, 9));
    expect(entity.answeredAt, DateTime.utc(2026, 9, 14, 8, 30));
    expect(entity.createdAt, DateTime.utc(2026, 9, 14, 8));
  });

  test('uses an Ask-list answer preview when the full answer is absent', () {
    final response = AskTurnResponse.fromJson({
      'id': 'turn-1',
      'sessionId': 'session-1',
      'question': 'What should I focus on?',
      'answerPreview': '**Focus** on steady work.',
      'status': 'answered',
      'mode': 'vedic',
      'envelopeOpenedAt': '2026-09-14T09:00:00.000Z',
      'createdAt': '2026-09-14T08:00:00.000Z',
    });

    expect(response.toEntity().answer, '**Focus** on steady work.');
  });
}
