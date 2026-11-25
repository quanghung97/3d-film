import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/data/transit/models/local/upcoming_transit_cache_record.dart';
import 'package:astara/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/entities/transit_why.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';

import '../../../support/fake_transit_api.dart';

void main() {
  test('narrative start drives event dates while source order is retained', () {
    final first = FakeTransitApi.upcomingCardJson()
      ..['narrativeWindow'] = {
        'startAtUtc': '2026-12-02T00:00:00.000Z',
        'startAtLocal': '2026-12-02T07:00:00+07:00',
        'endAtUtc': '2026-12-09T00:00:00.000Z',
        'endAtLocal': '2026-12-09T07:00:00+07:00',
        'precision': 'computed-transition',
        'role': 'transition',
      };
    final second = FakeTransitApi.upcomingCardJson()..['id'] = 'second';
    final events = UpcomingTransitsResponse.fromJson({
      'cards': [first, second],
    }).toEntities();
    expect(events.map((event) => event.id), ['card-saturn', 'second']);
    expect(events.first.occursAt, DateTime.utc(2026, 12, 2).toLocal());
    expect(events.last.occursAt, DateTime.utc(2026, 11, 27, 7).toLocal());
    final cached = events.first.toCacheRecord();
    final encoded =
        jsonDecode(jsonEncode(cached.toJson())) as Map<String, dynamic>;
    expect(CachedUpcomingTransit.fromJson(encoded).toEntity(), events.first);
    expect(
      events.first.narrativeWindow!.startAtLocal,
      '2026-12-02T07:00:00+07:00',
    );
    expect(events.first.narrativeWindow!.endAtUtc, DateTime.utc(2026, 12, 9));
  });

  test('incomplete windows keep sort time and preserve open metadata', () {
    for (final start in <String?>[null, '', 'not-a-date']) {
      final card = FakeTransitApi.upcomingCardJson()
        ..['narrativeWindow'] = {
          'startAtUtc': start,
          'startAtLocal': '',
          'endAtUtc': '',
          'endAtLocal': '',
          'precision': 'future-precision',
          'role': 'future-role',
        };
      final event = UpcomingTransitsResponse.fromJson({
        'cards': [card],
      }).toEntities().single;
      expect(event.occursAt, DateTime.utc(2026, 11, 27, 7).toLocal());
      expect(event.narrativeWindow!.startAtUtc, isNull);
      expect(event.narrativeWindow!.endAtUtc, isNull);
      expect(event.narrativeWindow!.precision, 'future-precision');
      expect(event.narrativeWindow!.role, 'future-role');
    }
  });

  test('retains timing through the response, entity and cache', () {
    for (final timing in ['just_happened', 'ongoing', 'future']) {
      final response = UpcomingTransitsResponse.fromJson({
        'cards': [FakeTransitApi.upcomingCardJson()..['timing'] = timing],
      });
      final encoded =
          jsonDecode(jsonEncode(response.toJson())) as Map<String, dynamic>;
      final encodedCard =
          (encoded['cards'] as List<dynamic>).single as Map<String, dynamic>;
      expect(encodedCard['timing'], timing);
      final event = response.toEntities().single;
      final cached = event.toCacheRecord();
      expect(cached.toJson()['timing'], timing);
      expect(CachedUpcomingTransit.fromJson(cached.toJson()).toEntity(), event);
    }
  });

  test('missing or null timing defaults to future; unknown stays unknown', () {
    for (final (wire, expected) in [
      (null, 'future'),
      ('new_timing', 'unknown'),
    ]) {
      final response = UpcomingTransitsResponse.fromJson({
        'cards': [FakeTransitApi.upcomingCardJson()..['timing'] = wire],
      });
      expect(
        response.toEntities().single.toCacheRecord().toJson()['timing'],
        expected,
      );
    }
    final event = UpcomingTransitsResponse.fromJson({
      'cards': [FakeTransitApi.upcomingCardJson()],
    }).toEntities().single;
    final oldRecord = event.toCacheRecord().toJson()..remove('timing');
    expect(
      CachedUpcomingTransit.fromJson(oldRecord).toJson()['timing'],
      'future',
    );
  });

  test('missing and empty question lists decode as no suggestions', () {
    for (final card in [
      FakeTransitApi.upcomingCardJson(chatQuestions: []),
      FakeTransitApi.upcomingCardJson()..remove('chatQuestions'),
    ]) {
      final response = UpcomingTransitsResponse.fromJson({
        'cards': [card],
      });
      expect(response.toEntities().single.chatQuestions, isEmpty);
    }
  });

  test('retains every suggested question in the wire response and cache', () {
    final questions = ['What should I focus on?', 'How can I prepare?'];
    final card = FakeTransitApi.upcomingCardJson()
      ..['chatQuestions'] = questions;
    final response = UpcomingTransitsResponse.fromJson({
      'cards': [card],
    });
    final encoded =
        jsonDecode(jsonEncode(response.toJson())) as Map<String, dynamic>;
    final encodedCard =
        (encoded['cards'] as List<dynamic>).single as Map<String, dynamic>;
    expect(encodedCard['chatQuestions'], questions);
    expect(
      response.toEntities().single.toCacheRecord().toJson()['chatQuestions'],
      questions,
    );
  });

  test('retains rework topics through the response and upcoming cache', () {
    final topic = <String, dynamic>{
      'topicId': 'career',
      'label': 'Career',
      'title': 'A steadier direction',
      'narrative': 'Choose the work that compounds over time.',
      'chatQuestion': 'What should I prioritize at work?',
    };
    final response = UpcomingTransitsResponse.fromJson({
      'cards': [
        FakeTransitApi.upcomingCardJson()
          ..['masterTitle'] = 'The long view'
          ..['house'] = 10
          ..['topics'] = [topic],
      ],
    });

    final encodedResponse =
        jsonDecode(jsonEncode(response.toJson())) as Map<String, dynamic>;
    final encodedCard =
        (encodedResponse['cards'] as List<dynamic>).single
            as Map<String, dynamic>;
    expect(encodedCard['masterTitle'], 'The long view');
    expect(encodedCard['house'], 10);
    expect(encodedCard['topics'], [topic]);

    final event = response.toEntities().single;
    expect(event.masterTitle, 'The long view');
    expect(event.house, 10);
    expect(
      event.topics
          .map(
            (topic) => [
              topic.topicId,
              topic.label,
              topic.title,
              topic.narrative,
              topic.chatQuestion,
            ],
          )
          .toList(),
      [
        [
          'career',
          'Career',
          'A steadier direction',
          'Choose the work that compounds over time.',
          'What should I prioritize at work?',
        ],
      ],
    );
    final encodedCache =
        jsonDecode(jsonEncode(event.toCacheRecord().toJson()))
            as Map<String, dynamic>;
    expect(encodedCache['masterTitle'], 'The long view');
    expect(encodedCache['house'], 10);
    expect(encodedCache['topics'], [topic]);

    final restored =
        jsonDecode(
              jsonEncode(
                CachedUpcomingTransit.fromJson(
                  encodedCache,
                ).toEntity().toCacheRecord().toJson(),
              ),
            )
            as Map<String, dynamic>;
    expect(restored['masterTitle'], 'The long view');
    expect(restored['house'], 10);
    expect(restored['topics'], [topic]);
  });

  test('older cache entries default to no rework topics', () {
    final oldEvent = UpcomingTransitsResponse.fromJson({
      'cards': [FakeTransitApi.upcomingCardJson()],
    }).toEntities().single;
    final oldRecord = oldEvent.toCacheRecord().toJson()
      ..remove('masterTitle')
      ..remove('house')
      ..remove('topics');

    final restored = CachedUpcomingTransit.fromJson(oldRecord).toJson();

    expect(restored['masterTitle'], isNull);
    expect(restored['house'], isNull);
    expect(restored['topics'], isEmpty);
  });

  List<TransitEvent> map(List<Map<String, dynamic>> cards) =>
      UpcomingTransitsResponse.fromJson(
        FakeTransitApi.upcomingTransitsPayload(cards: cards),
      ).toEntities();

  test('maps a card onto the transit the orbit draws', () {
    final transit = map([FakeTransitApi.upcomingCardJson()]).single;

    expect(transit.id, 'card-saturn');
    expect(transit.planet, AstrologyPlanet.saturn);
    expect(transit.sign, ZodiacSign.pisces);
    expect(transit.type, TransitEventType.signChange);
    expect(transit.nakshatra, '');
    expect(transit.title, 'Steady work, lasting results');
    expect(transit.description, 'Saturn settles into your 12th house.');
    expect(
      transit.astroNote,
      'Saturn transits your 12th house in Pisces during your Moon–Saturn '
      'period.',
    );
    expect(transit.chatQuestions, ['What should I let go of this season?']);
    expect(transit.occursAt, DateTime.utc(2026, 11, 27, 7).toLocal());
    expect(transit.occursAt.isUtc, isFalse);
    expect(transit.entryAt, DateTime.utc(2026, 11, 20).toLocal());
    expect(transit.exitAt, DateTime.utc(2027, 1, 10, 12, 30).toLocal());
  });

  test('retains the structured why supplied by the partner', () {
    final card =
        jsonDecode(
              File(
                'test/fixtures/transit/upcoming_transit_card.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    final response = UpcomingTransitsResponse.fromJson({
      'cards': [
        {...card, 'planet': 'Sun', 'sign': 'Virgo'},
      ],
    });
    final encoded =
        jsonDecode(jsonEncode(response.toJson())) as Map<String, dynamic>;

    final expectedWhy = card['why'] as Map<String, dynamic>;
    // Cached JSON uses the canonical node spelling; display uses why.mode.
    final periods = expectedWhy['dashaPeriods'] as List<dynamic>;
    (periods[2] as Map<String, dynamic>)['lord'] = 'Rahu';
    final cards = encoded['cards'] as List<dynamic>;
    expect((cards.single as Map<String, dynamic>)['why'], expectedWhy);
  });

  test('retains the exact milestone supplied by the backend', () {
    final card = FakeTransitApi.upcomingCardJson();
    (card['milestones'] as Map<String, dynamic>)['exactAtUtc'] =
        '2026-11-27T07:00:00.000Z';
    final response = UpcomingTransitsResponse.fromJson({
      'cards': [card],
    });
    final encoded =
        jsonDecode(jsonEncode(response.toJson())) as Map<String, dynamic>;
    final encodedCard =
        (encoded['cards'] as List<dynamic>).single as Map<String, dynamic>;

    expect(
      (encodedCard['milestones'] as Map<String, dynamic>)['exactAtUtc'],
      '2026-11-27T07:00:00.000Z',
    );
    expect(
      response.toEntities().single.exactAt,
      DateTime.utc(2026, 11, 27, 7).toLocal(),
    );
  });

  test('maps the new partner card without top-level planet or sign', () {
    final card =
        jsonDecode(
              File(
                'test/fixtures/transit/upcoming_transit_card.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    final event = map([card]).single;
    final why = event.why!;

    expect(event.planet, AstrologyPlanet.sun);
    expect(event.sign, ZodiacSign.virgo);
    expect(why.mode, AstrologyMode.western);
    expect(why.transit.map((fact) => fact.planet), [
      AstrologyPlanet.sun,
      AstrologyPlanet.saturn,
    ]);
    expect(why.transit.map((fact) => fact.house), [6, 12]);
    expect(why.transit.map((fact) => fact.source), ['aspect', 'aspect']);
    expect(why.dashaPeriods.map((period) => period.tier), [
      TransitDashaTier.maha,
      TransitDashaTier.antar,
      TransitDashaTier.praty,
    ]);
    expect(why.dashaPeriods.last.lord, AstrologyPlanet.rahu);
    expect(why.dashaPeriods.last.governedHouses, isEmpty);
    expect(why.dashaPeriods.last.occupiedHouse, 5);
    expect(why.dashaPeriods.last.activatedHouses, [5]);
    expect(why.matches.map((match) => match.relation), [
      TransitMatchRelation.direct,
      TransitMatchRelation.indirect,
      TransitMatchRelation.indirect,
    ]);
    expect(why.primaryMatch, why.matches.first);
    expect(why.houseThemes.map((theme) => theme.house), [6, 12]);
    expect(why.houseThemes.last.theme, 'expenditure');
  });

  test('old backend cards keep working without why', () {
    expect(map([FakeTransitApi.upcomingCardJson()]).single.why, isNull);
  });

  test('legacy cards keep their flat reading without rework topics', () {
    final card = FakeTransitApi.upcomingCardJson()
      ..remove('house')
      ..remove('masterTitle')
      ..remove('topics');
    final event = map([card]).single;

    expect(event.title, 'Steady work, lasting results');
    expect(event.description, 'Saturn settles into your 12th house.');
    expect(event.chatQuestions, ['What should I let go of this season?']);
    expect(event.masterTitle, isNull);
    expect(event.house, isNull);
    expect(event.topics, isEmpty);
  });

  test(
    'accepts missing matches, absent natal placement and empty milestones',
    () {
      final card =
          jsonDecode(
                File(
                  'test/fixtures/transit/upcoming_transit_card.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final why = card['why'] as Map<String, dynamic>;
      why.remove('primaryMatch');
      why['matches'] = <Object?>[];
      final periods = why['dashaPeriods'] as List<dynamic>;
      (periods.first as Map<String, dynamic>).remove('occupiedHouse');
      card['milestones'] = {
        'entryAtUtc': '',
        'exactAtUtc': '',
        'exitAtUtc': '',
      };

      final event = map([card]).single;

      expect(event.why!.matches, isEmpty);
      expect(event.why!.primaryMatch, isNull);
      expect(event.why!.dashaPeriods.first.occupiedHouse, isNull);
      expect(event.entryAt, isNull);
      expect(event.exactAt, isNull);
      expect(event.exitAt, isNull);
    },
  );

  test('draws an aspect card as its first planet', () {
    final transit = map([
      FakeTransitApi.upcomingCardJson(
        id: 'card-aspect',
        kind: 'aspect',
        eventType: 'Aspect',
        planet: 'Mars',
        sign: 'Leo',
      ),
    ]).single;

    expect(transit.planet, AstrologyPlanet.mars);
    expect(transit.sign, ZodiacSign.leo);
    expect(
      transit.type,
      TransitEventType.unknown,
      reason: 'an event type this build does not know stays renderable',
    );
  });

  test('drops a card whose planet this build does not know', () {
    final transits = map([
      FakeTransitApi.upcomingCardJson(id: 'card-1', planet: 'Sun'),
      FakeTransitApi.upcomingCardJson(id: 'card-2', planet: 'Chiron'),
      FakeTransitApi.upcomingCardJson(id: 'card-3', planet: 'Moon'),
    ]);

    expect(transits.map((transit) => transit.id), ['card-1', 'card-3']);
  });

  test('keeps the partner order, soonest first', () {
    final transits = map([
      FakeTransitApi.upcomingCardJson(
        id: 'soonest',
        sortAtUtc: '2026-10-05T00:00:00.000Z',
      ),
      FakeTransitApi.upcomingCardJson(
        id: 'later',
        sortAtUtc: '2026-12-05T00:00:00.000Z',
      ),
    ]);

    expect(transits.map((transit) => transit.id), ['soonest', 'later']);
  });

  test('leaves a missing entry or exit milestone empty', () {
    final transit = map([
      FakeTransitApi.upcomingCardJson(entryAtUtc: null, exitAtUtc: null),
    ]).single;

    expect(transit.entryAt, isNull);
    expect(transit.exitAt, isNull);
  });

  test('treats text the partner has none of as absent', () {
    final transit = map([
      FakeTransitApi.upcomingCardJson(astroNote: '', chatQuestions: ['  ']),
    ]).single;

    expect(transit.astroNote, isNull);
    expect(transit.chatQuestions, isEmpty);
  });

  test('an unrecognised sign decodes without failing the list', () {
    final transit = map([
      FakeTransitApi.upcomingCardJson(sign: 'Ophiuchus'),
    ]).single;

    expect(transit.sign, ZodiacSign.unknown);
  });

  test('reads an empty answer as no transits', () {
    expect(
      UpcomingTransitsResponse.fromJson(const {
        'cards': <Object?>[],
        'empty': true,
      }).toEntities(),
      isEmpty,
    );
  });
}
