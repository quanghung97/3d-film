import 'dart:async';
import 'dart:convert';

import 'package:astara/data/film/models/film_upcoming_response.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/film/film_upcoming.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:astara/presentation/film/film_upcoming_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'forwards ordered Core topics, question availability, timing and dates',
    () async {
      final anchor = DateTime.utc(2026, 12, 8);
      final atUtcMs = anchor.millisecondsSinceEpoch;
      final deck = FilmUpcomingResponse.fromJson({
        'asOf': anchor.toIso8601String(),
        'sky': {
          'utcMs': atUtcMs,
          'bodies': [
            for (final planet in AstrologyPlanet.values)
              if (planet != AstrologyPlanet.unknown)
                {
                  'planet': planet.wireValue,
                  'longitudeDeg': 10,
                  'latitudeDeg': 0,
                  'distanceAu': 1,
                  'longitudeSpeedDegPerDay': 1,
                },
          ],
        },
        'cards': [
          for (final timing in [
            'just_happened',
            'ongoing',
            'future',
            null,
            'new_value',
          ])
            {
              'id': timing ?? 'legacy',
              'masterTitle': 'Story',
              'sortAtUtc': anchor.toIso8601String(),
              'topics': [
                for (final (id, label) in [
                  ('work', 'Công việc'),
                  ('friends', 'Bạn bè'),
                ])
                  {
                    'topicId': id,
                    'label': label,
                    'title': 'Câu chuyện về $label',
                    'narrative': '**$label**',
                    'chatQuestion': id == 'work'
                        ? 'Hôm nay nên chú ý điều gì?'
                        : ' ',
                  },
              ],
              'timing': ?timing,
              if (timing == 'ongoing')
                'milestones': {
                  'entryAtUtc': '2026-12-05T10:15:00.000Z',
                  'exactAtUtc': '',
                  'exitAtUtc': '2026-12-12T06:30:00.000Z',
                },
            },
        ],
      }).toEntity(atUtcMs);
      final reply = Completer<String>();
      final bridge = FilmUpcomingBridge(
        _Repository(deck),
        runJavaScript: (script) async => reply.complete(script),
      );
      addTearDown(bridge.cancel);

      expect(
        bridge.handleMessage({
          'type': 'upcoming.request',
          'requestId': 1,
          'atUtcMs': atUtcMs,
          'language': 'vi',
        }),
        isTrue,
      );
      final script = await reply.future;
      const prefix = 'window.AstaraFilm?.receiveUpcoming?.(1, JSON.parse(';
      final payload =
          jsonDecode(
                jsonDecode(script.substring(prefix.length, script.length - 3))
                    as String,
              )
              as Map<String, dynamic>;
      final cards = (payload['cards'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      expect(cards.map((card) => card['timing']), [
        'just_happened',
        'ongoing',
        'future',
        null,
        null,
      ]);
      expect(cards[1]['milestones'], {
        'entryAtUtc': '2026-12-05T10:15:00.000Z',
        'exitAtUtc': '2026-12-12T06:30:00.000Z',
      });
      expect(cards[3]['milestones'], isEmpty);
      expect(cards[1]['topics'], [
        {
          'topicId': 'work',
          'label': 'Công việc',
          'title': 'Câu chuyện về Công việc',
          'narrative': '**Công việc**',
          'canAsk': true,
        },
        {
          'topicId': 'friends',
          'label': 'Bạn bè',
          'title': 'Câu chuyện về Bạn bè',
          'narrative': '**Bạn bè**',
          'canAsk': false,
        },
      ]);
      expect(
        bridge
            .questionTopic(
              atUtcMs: atUtcMs,
              eventId: 'ongoing',
              topicId: 'work',
            )
            ?.topic
            .chatQuestion,
        'Hôm nay nên chú ý điều gì?',
      );
      for (final (anchor, event, topic) in [
        (atUtcMs + 1, 'ongoing', 'work'),
        (atUtcMs, 'missing', 'work'),
        (atUtcMs, 'ongoing', 'friends'),
      ]) {
        expect(
          bridge.questionTopic(atUtcMs: anchor, eventId: event, topicId: topic),
          isNull,
        );
      }
    },
  );
}

final class _Repository implements IFilmUpcomingRepository {
  const _Repository(this.deck);

  final FilmUpcoming deck;

  @override
  Stream<FilmUpcoming> read({required int atUtcMs, required String language}) =>
      Stream.value(deck);
}
