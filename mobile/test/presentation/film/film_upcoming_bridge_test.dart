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
    'forwards the Core timing and accepts old or unknown timing values',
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
              'topics': [],
              'timing': ?timing,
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
