import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';

import '../../../support/fake_transit_api.dart';

void main() {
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
    expect(transit.chatQuestion, 'What should I let go of this season?');
    expect(transit.occursAt, DateTime.utc(2026, 11, 27, 7).toLocal());
    expect(transit.occursAt.isUtc, isFalse);
    expect(transit.entryAt, DateTime.utc(2026, 11, 20).toLocal());
    expect(transit.exitAt, DateTime.utc(2027, 1, 10, 12, 30).toLocal());
  });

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
      FakeTransitApi.upcomingCardJson(astroNote: '', chatQuestion: '  '),
    ]).single;

    expect(transit.astroNote, isNull);
    expect(transit.chatQuestion, isNull);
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
