import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_dasha_timeline_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';

void main() {
  test(
    'decodes ruler identifiers as canonical planets and keeps wire values',
    () {
      final response = SynastryDashaTimelineResponse.fromJson(_timelineJson());
      final dto = response.points.single;
      final point = response.toEntity().points.single;
      expect(dto.mahaLordA, AstrologyPlanet.mercury);
      expect(point.mahaLordA, AstrologyPlanet.mercury);
      expect(point.antarLordA, AstrologyPlanet.mercury);
      expect(point.pratyantarLordA, AstrologyPlanet.venus);
      expect(point.mahaLordB, AstrologyPlanet.venus);
      expect(point.antarLordB, AstrologyPlanet.venus);
      expect(point.pratyantarLordB, AstrologyPlanet.mercury);
      expect(dto.toJson()['mahaLordA'], 'Mercury');
      expect(dto.toJson()['pratyantarLordA'], 'Venus');
    },
  );

  test('unknown ruler identifiers use the safe localized planet fallback', () {
    final json = _timelineJson();
    final pointJson = (json['points'] as List<Map<String, dynamic>>).single;
    for (final field in [
      'mahaLordA',
      'antarLordA',
      'pratyantarLordA',
      'mahaLordB',
      'antarLordB',
      'pratyantarLordB',
    ]) {
      pointJson[field] = 'Future body';
    }
    final point = SynastryDashaTimelineResponse.fromJson(
      json,
    ).toEntity().points.single;
    expect(point.mahaLordA, AstrologyPlanet.unknown);
    expect(point.antarLordA, AstrologyPlanet.unknown);
    expect(point.pratyantarLordA, AstrologyPlanet.unknown);
    expect(point.mahaLordB, AstrologyPlanet.unknown);
    expect(point.antarLordB, AstrologyPlanet.unknown);
    expect(point.pratyantarLordB, AstrologyPlanet.unknown);
  });

  test('preserves the engine-authored point meaning in JSON and domain', () {
    const meaning =
        'Sao Thủy của A hợp với Sao Kim của B, giúp hai bạn dễ nói rõ mong muốn.';
    final response = SynastryDashaTimelineResponse.fromJson(
      _timelineJson(meaning: meaning),
    );

    expect(response.points.single.meaning, meaning);
    expect(response.points.single.toJson()['meaning'], meaning);
    expect(response.toEntity().points.single.meaning, meaning);
  });

  test(
    'preserves Markdown explanation separately from contributing events',
    () {
      const meaning = '**Communicate** with *care*.\n\n- Listen first.';
      final json = _timelineJson(meaning: meaning);
      final pointJson = (json['points'] as List<Map<String, dynamic>>).single;
      pointJson['events'] = [
        {
          'kind': 'ingress',
          'planet': 'Jupiter',
          'occursAtUtc': '2026-10-17T00:00:00Z',
          'detail': 'A distinct transit event.',
        },
      ];
      final response = SynastryDashaTimelineResponse.fromJson(json);
      final point = response.toEntity().points.single;
      expect(point.meaning, meaning);
      expect(point.events!.single.detail, 'A distinct transit event.');
      expect(response.points.single.toJson()['meaning'], meaning);
    },
  );

  test('accepts a legacy point with no meaning', () {
    final response = SynastryDashaTimelineResponse.fromJson(_timelineJson());

    expect(response.points.single.meaning, isNull);
    expect(response.points.single.toJson()['meaning'], isNull);
    expect(response.toEntity().points.single.meaning, isNull);
  });

  test('accepts a point with an explicit null meaning', () {
    final response = SynastryDashaTimelineResponse.fromJson(
      _timelineJson(meaning: null),
    );

    expect(response.points.single.meaning, isNull);
    expect(response.points.single.toJson()['meaning'], isNull);
    expect(response.toEntity().points.single.meaning, isNull);
  });
}

const _absentMeaning = Object();

Map<String, dynamic> _timelineJson({Object? meaning = _absentMeaning}) => {
  'windowPreset': '3y',
  'granularity': 'month',
  'anchorDate': '2026-10-16',
  'from': '2026-10-01',
  'to': '2026-10-31',
  'points': [
    {
      'startDate': '2026-10-01',
      'endDate': '2026-10-31',
      'representativeDate': '2026-10-16',
      'mahaLordA': 'Mercury',
      'antarLordA': 'Mercury',
      'pratyantarLordA': 'Venus',
      'mahaLordB': 'Venus',
      'antarLordB': 'Venus',
      'pratyantarLordB': 'Mercury',
      'tag': 'supportive',
      'score': 0.5,
      'signals': {'relationship': 1, 'strength': 0, 'varga': 0},
      if (!identical(meaning, _absentMeaning)) 'meaning': meaning,
    },
  ],
};
