import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/rectification/models/responses/rectification_session_response.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';

void main() {
  group('RectificationSessionResponse.fromJson / toEntity', () {
    Map<String, dynamic> baseJson() => {
      'id': 'rect-session-1',
      'status': 'collecting',
      'isFirst': true,
      'timeRangeLimit': {'start': '10:00', 'end': '14:00'},
      'questionCount': 1,
      'proposedTimes': <Object?>[],
      'events': [
        {
          'id': 'event-1',
          'eventText': 'Chào bạn',
          'createdAt': '2026-01-01T08:00:00.000Z',
          'author': 'assistant',
        },
      ],
    };

    test(
      'maps the events wire key into domain messages, preserving author',
      () {
        final entity = RectificationSessionResponse.fromJson(
          baseJson(),
        ).toEntity();

        expect(entity.messages, hasLength(1));
        expect(entity.messages.single.content, 'Chào bạn');
        expect(
          entity.messages.single.author,
          RectificationMessageAuthor.assistant,
        );
      },
    );

    test('an event missing author (pre-A2 backend) defaults to user '
        'authorship, not assistant, even though the fixture event was '
        'assistant-authored content', () {
      final json = baseJson();
      (json['events'] as List)[0] =
          (json['events'] as List)[0] as Map<String, dynamic>..remove('author');
      final entity = RectificationSessionResponse.fromJson(json).toEntity();

      expect(entity.messages.single.author, RectificationMessageAuthor.user);
    });

    test('fails fast when an event author is unknown', () {
      final json = baseJson();
      ((json['events'] as List).single as Map<String, dynamic>)['author'] =
          'system';

      expect(
        () => RectificationSessionResponse.fromJson(json),
        throwsA(isA<Error>()),
      );
    });

    test('fails fast when the persisted session status is unknown', () {
      final json = baseJson()..['status'] = 'paused';

      expect(
        () => RectificationSessionResponse.fromJson(json),
        throwsA(isA<Error>()),
      );
    });

    test('maps a YYYY-MM-DD freeSwapUntil to the last instant of that day, '
        'device-local', () {
      final json = baseJson();
      json['freeSwapUntil'] = '2026-03-05';
      final entity = RectificationSessionResponse.fromJson(json).toEntity();

      expect(entity.freeSwapUntil, DateTime(2026, 3, 5, 23, 59, 59, 999));
    });

    test('freeSwapUntil stays null when absent', () {
      final entity = RectificationSessionResponse.fromJson(
        baseJson(),
      ).toEntity();

      expect(entity.freeSwapUntil, isNull);
    });

    test('ignores an extra unmodelled wire key such as reRectQuotaUsed', () {
      final json = baseJson()..['reRectQuotaUsed'] = 2;
      final entity = RectificationSessionResponse.fromJson(json).toEntity();

      expect(entity.id, 'rect-session-1');
      expect(entity.status, RectificationStatus.collecting);
    });
  });
}
