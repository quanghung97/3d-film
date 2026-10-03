import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/transit/models/responses/transit_news_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';

void main() {
  Map<String, dynamic> eventJson({
    String id = 'evt-1',
    String eventType = 'Nakshatra_Change',
    String planet = 'Moon',
    String sign = 'Taurus',
  }) => <String, dynamic>{
    'id': id,
    'planet': planet,
    'eventType': eventType,
    'occursAtUtc': '2026-09-21T02:00:00.000Z',
    'occursAtLocal': '2026-09-21T09:00:00+07:00',
    'timezone': 'Asia/Ho_Chi_Minh',
    // `from` and `to` are the previous/next position values, not timestamps.
    'from': 'Chitra',
    'to': 'Swati',
    'longitude': 45.5,
    'sign': sign,
    'nakshatra': 'Rohini',
    'nakshatraLord': 'Moon',
    'pada': 2,
  };

  Map<String, dynamic> aspectJson({
    String aspectingPlanet = 'Moon',
    String aspectedPlanet = 'Mercury',
    String aspectingSign = 'Aries',
    String aspectedSign = 'Libra',
    int aspectHouse = 7,
    String westernEquivalentAspectType = 'OPPOSITION',
    bool aspectedRetrograde = false,
  }) => <String, dynamic>{
    'pairKey': '$aspectingPlanet:$aspectedPlanet:${aspectHouse}th House',
    'aspectingPlanet': aspectingPlanet,
    'aspectedPlanet': aspectedPlanet,
    'aspectType': '${aspectHouse}th House',
    'aspectHouse': aspectHouse,
    'westernEquivalentAspectType': westernEquivalentAspectType,
    'aspectSource': 'PARASHARA_DRISHTI',
    'entryAtUtc': '2026-09-21T00:56:00.000Z',
    'entryAtLocal': '2026-09-21T07:56:00+07:00',
    'exactAtUtc': '2026-09-21T02:50:00.000Z',
    'exactAtLocal': '2026-09-21T09:50:00+07:00',
    'exitAtUtc': '2026-09-21T04:45:00.000Z',
    'exitAtLocal': '2026-09-21T11:45:00+07:00',
    'timezone': 'Asia/Ho_Chi_Minh',
    'orb': 0.0000567,
    'aspectingRetrograde': false,
    'aspectedRetrograde': aspectedRetrograde,
    'aspectingSign': aspectingSign,
    'aspectedSign': aspectedSign,
  };

  TransitNewsResponse parse({
    List<dynamic> events = const <dynamic>[],
    List<dynamic> aspects = const <dynamic>[],
  }) => TransitNewsResponse.fromJson(<String, dynamic>{
    'events': events,
    'aspects': aspects,
    'asOf': '2026-09-21T02:00:00.000Z',
    'empty': events.isEmpty && aspects.isEmpty,
  });

  test('maps the transit-news wire contract to domain events', () {
    final response = TransitNewsResponse.fromJson(<String, dynamic>{
      'events': <dynamic>[eventJson()],
      'aspects': <dynamic>[],
      'asOf': '2026-09-21T02:00:00.000Z',
      'empty': false,
    });

    final events = response.toEntities();

    expect(events, hasLength(1));
    final event = events.single;
    expect(event.id, 'evt-1');
    expect(event.planet, AstrologyPlanet.moon);
    expect(event.type, TransitEventType.nakshatraChange);
    expect(event.sign, ZodiacSign.taurus);
    expect(event.nakshatra, 'Rohini');
    expect(
      event.occursAt,
      DateTime.parse('2026-09-21T02:00:00.000Z').toLocal(),
      reason: 'the event timing comes from occursAtUtc, not position values',
    );
    expect(
      event.title,
      isNull,
      reason: 'the partner does not send a headline yet',
    );
  });

  test('maps an optional headline when the feed supplies one', () {
    final response = TransitNewsResponse.fromJson(<String, dynamic>{
      'events': <dynamic>[
        {...eventJson(), 'title': 'A changing rhythm around marriage'},
      ],
      'aspects': <dynamic>[],
      'asOf': '2026-09-21T02:00:00.000Z',
      'empty': false,
    });

    expect(
      response.toEntities().single.title,
      'A changing rhythm around marriage',
    );
  });

  test('maps every event type the engine classifies', () {
    const cases = <String, TransitEventType>{
      'Sign_Change': TransitEventType.signChange,
      'Nakshatra_Change': TransitEventType.nakshatraChange,
      'Lunar_Mansion_Change': TransitEventType.lunarMansionChange,
      'Pada_Change': TransitEventType.padaChange,
      'Quarter_Change': TransitEventType.quarterChange,
      'Retrograde': TransitEventType.retrograde,
      'Direct': TransitEventType.direct,
    };

    for (final entry in cases.entries) {
      final response = TransitNewsResponse.fromJson(<String, dynamic>{
        'events': <dynamic>[eventJson(eventType: entry.key)],
        'aspects': <dynamic>[],
        'asOf': '2026-09-21T02:00:00.000Z',
        'empty': false,
      });

      expect(response.toEntities().single.type, entry.value);
    }
  });

  test('parses western-mode events with lunarMansion instead of nakshatra', () {
    final westernEvent = eventJson(eventType: 'Lunar_Mansion_Change')
      ..remove('nakshatra')
      ..['lunarMansion'] = 'The Weaver';

    final response = parse(events: <dynamic>[westernEvent]);

    expect(response.toEntities().single.nakshatra, 'The Weaver');
    expect(
      response.toEntities().single.type,
      TransitEventType.lunarMansionChange,
    );
  });

  test('keeps an unrecognised event type as a row rather than dropping the '
      'whole feed, since the engine owns that value set', () {
    final response = TransitNewsResponse.fromJson(<String, dynamic>{
      'events': <dynamic>[eventJson(eventType: 'Some_Future_Kind')],
      'aspects': <dynamic>[],
      'asOf': '2026-09-21T02:00:00.000Z',
      'empty': false,
    });

    expect(response.toEntities().single.type, TransitEventType.unknown);
  });

  test('maps an empty feed to no events, which is a valid state', () {
    final response = TransitNewsResponse.fromJson(<String, dynamic>{
      'events': <dynamic>[],
      'aspects': <dynamic>[],
      'asOf': '2026-09-21T02:00:00.000Z',
      'empty': true,
    });

    expect(response.toEntities(), isEmpty);
  });

  group('planet and sign enums', () {
    test('narrows every planet the feeds report, nodes included', () {
      const cases = <String, AstrologyPlanet>{
        'Sun': AstrologyPlanet.sun,
        'Moon': AstrologyPlanet.moon,
        'Mercury': AstrologyPlanet.mercury,
        'Venus': AstrologyPlanet.venus,
        'Mars': AstrologyPlanet.mars,
        'Jupiter': AstrologyPlanet.jupiter,
        'Saturn': AstrologyPlanet.saturn,
        'Rahu': AstrologyPlanet.rahu,
        'Ketu': AstrologyPlanet.ketu,
        'Uranus': AstrologyPlanet.uranus,
        'Neptune': AstrologyPlanet.neptune,
        'Pluto': AstrologyPlanet.pluto,
      };

      for (final entry in cases.entries) {
        final response = parse(events: <dynamic>[eventJson(planet: entry.key)]);
        expect(response.toEntities().single.planet, entry.value);
      }
    });

    test('narrows every zodiac sign', () {
      const cases = <String, ZodiacSign>{
        'Aries': ZodiacSign.aries,
        'Taurus': ZodiacSign.taurus,
        'Gemini': ZodiacSign.gemini,
        'Cancer': ZodiacSign.cancer,
        'Leo': ZodiacSign.leo,
        'Virgo': ZodiacSign.virgo,
        'Libra': ZodiacSign.libra,
        'Scorpio': ZodiacSign.scorpio,
        'Sagittarius': ZodiacSign.sagittarius,
        'Capricorn': ZodiacSign.capricorn,
        'Aquarius': ZodiacSign.aquarius,
        'Pisces': ZodiacSign.pisces,
      };

      for (final entry in cases.entries) {
        final response = parse(events: <dynamic>[eventJson(sign: entry.key)]);
        expect(response.toEntities().single.sign, entry.value);
      }
    });

    test('falls back to unknown for a body this build has no name for, '
        'rather than failing the whole feed', () {
      final response = parse(events: <dynamic>[eventJson(planet: 'Eris')]);

      expect(response.toEntities().single.planet, AstrologyPlanet.unknown);
    });

    test('falls back to unknown for an unrecognised sign', () {
      final response = parse(events: <dynamic>[eventJson(sign: 'Ophiuchus')]);

      expect(response.toEntities().single.sign, ZodiacSign.unknown);
    });
  });

  group('aspects', () {
    test('accepts an aspect with every field absent', () {
      final aspect = parse(
        aspects: <dynamic>[<String, dynamic>{}],
      ).toAspects().single;

      expect(aspect.pairKey, isNull);
      expect(aspect.aspectingPlanet, isNull);
      expect(aspect.aspectedPlanet, isNull);
      expect(aspect.aspectingSign, isNull);
      expect(aspect.aspectedSign, isNull);
      expect(aspect.aspectHouse, isNull);
      expect(aspect.westernEquivalentAspectType, isNull);
      expect(aspect.aspectingRetrograde, isNull);
      expect(aspect.aspectedRetrograde, isNull);
      expect(aspect.entryAt, isNull);
      expect(aspect.exactAt, isNull);
      expect(aspect.exitAt, isNull);
      expect(aspect.description, isNull);
    });

    test('keeps missing entry and exact times nullable in the entity', () {
      final json = aspectJson()
        ..['entryAtUtc'] = null
        ..['exactAtUtc'] = null;

      final aspect = parse(aspects: <dynamic>[json]).toAspects().single;

      expect(aspect.entryAt, isNull);
      expect(aspect.exactAt, isNull);
      expect(aspect.identityKey, isNotEmpty);
    });

    test('maps an aspect with no known exit time', () {
      final json = aspectJson()
        ..['exitAtUtc'] = null
        ..['exitAtLocal'] = null;

      final aspect = parse(aspects: <dynamic>[json]).toAspects().single;

      expect(aspect.exitAt, isNull);
      expect(
        aspect.exactAt,
        DateTime.parse('2026-09-21T02:50:00.000Z').toLocal(),
      );
    });

    test('maps the aspect wire contract to domain aspects', () {
      final response = parse(aspects: <dynamic>[aspectJson()]);

      final aspect = response.toAspects().single;
      expect(aspect.pairKey, 'Moon:Mercury:7th House');
      expect(aspect.aspectingPlanet, AstrologyPlanet.moon);
      expect(aspect.aspectedPlanet, AstrologyPlanet.mercury);
      expect(aspect.aspectingSign, ZodiacSign.aries);
      expect(aspect.aspectedSign, ZodiacSign.libra);
      expect(aspect.aspectHouse, 7);
      expect(
        aspect.westernEquivalentAspectType,
        WesternEquivalentAspectType.opposition,
      );
      expect(aspect.aspectingRetrograde, isFalse);
      expect(
        aspect.exactAt,
        DateTime.parse('2026-09-21T02:50:00.000Z').toLocal(),
        reason: 'timings come from the *Utc fields, converted for display',
      );
      expect(
        aspect.entryAt,
        DateTime.parse('2026-09-21T00:56:00.000Z').toLocal(),
      );
      expect(
        aspect.exitAt,
        DateTime.parse('2026-09-21T04:45:00.000Z').toLocal(),
      );
    });

    test('maps every western equivalent the backend derives', () {
      const cases = <String, WesternEquivalentAspectType>{
        'CONJUNCTION': WesternEquivalentAspectType.conjunction,
        'SEXTILE': WesternEquivalentAspectType.sextile,
        'SQUARE': WesternEquivalentAspectType.square,
        'TRINE': WesternEquivalentAspectType.trine,
        'OPPOSITION': WesternEquivalentAspectType.opposition,
        'QUINCUNX': WesternEquivalentAspectType.quincunx,
        // UNKNOWN is an official backend wire value here, unlike the
        // defensive fallbacks on planet and sign.
        'UNKNOWN': WesternEquivalentAspectType.unknown,
      };

      for (final entry in cases.entries) {
        final response = parse(
          aspects: <dynamic>[
            aspectJson(westernEquivalentAspectType: entry.key),
          ],
        );
        expect(
          response.toAspects().single.westernEquivalentAspectType,
          entry.value,
        );
      }
    });

    test('identityKey distinguishes two windows of the same pair, which '
        'pairKey alone would collide on', () {
      final response = parse(
        aspects: <dynamic>[
          aspectJson(),
          <String, dynamic>{
            ...aspectJson(),
            'exactAtUtc': '2026-09-28T02:50:00.000Z',
          },
        ],
      );

      final aspects = response.toAspects();
      expect(aspects.first.pairKey, aspects.last.pairKey);
      expect(aspects.first.identityKey, isNot(aspects.last.identityKey));
    });

    test('parses an aspect from a backend older than the derivation, rather '
        'than throwing and blanking the whole section', () {
      // The regression: westernEquivalentAspectType was `required`, so a
      // payload without it threw ArgumentError. The repository rethrew that
      // as ApiException, the cubit mapped it to `failure`, and Home hid the
      // section — a whole empty feed over one absent display label.
      final legacy = Map<String, dynamic>.from(aspectJson())
        ..remove('westernEquivalentAspectType')
        ..remove('aspectSource');

      final response = parse(
        events: <dynamic>[eventJson()],
        aspects: <dynamic>[legacy],
      );

      expect(response.toEntities(), hasLength(1));
      final aspect = response.toAspects().single;
      expect(aspect.westernEquivalentAspectType, isNull);
      expect(
        aspect.aspectHouse,
        7,
        reason:
            'vedic wording still renders — it reads the house, not the '
            'derived western label',
      );
    });

    test('maps a feed with no aspects to none, which is a valid state', () {
      expect(parse(events: <dynamic>[eventJson()]).toAspects(), isEmpty);
    });
  });
}
