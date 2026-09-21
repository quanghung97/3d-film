import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/transit/models/responses/transit_news_response.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';

void main() {
  Map<String, dynamic> eventJson({
    String id = 'evt-1',
    String eventType = 'Nakshatra_Change',
  }) => <String, dynamic>{
    'id': id,
    'planet': 'Moon',
    'eventType': eventType,
    'occursAtUtc': '2026-09-21T02:00:00.000Z',
    'occursAtLocal': '2026-09-21T09:00:00+07:00',
    'timezone': 'Asia/Ho_Chi_Minh',
    'from': '2026-09-21T02:00:00.000Z',
    'to': '2026-09-21T16:00:00.000Z',
    'longitude': 45.5,
    'sign': 'Taurus',
    'nakshatra': 'Rohini',
    'nakshatraLord': 'Moon',
    'pada': 2,
  };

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
    expect(event.planet, 'Moon');
    expect(event.type, TransitEventType.nakshatraChange);
    expect(event.sign, 'Taurus');
    expect(event.nakshatra, 'Rohini');
    expect(
      event.from,
      DateTime.parse('2026-09-21T02:00:00.000Z').toLocal(),
      reason: 'timings are reported against the device clock',
    );
    expect(event.to, DateTime.parse('2026-09-21T16:00:00.000Z').toLocal());
  });

  test('maps every event type the engine classifies', () {
    const cases = <String, TransitEventType>{
      'Sign_Change': TransitEventType.signChange,
      'Nakshatra_Change': TransitEventType.nakshatraChange,
      'Pada_Change': TransitEventType.padaChange,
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
}
