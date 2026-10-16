import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_dasha_timeline_response.dart';

void main() {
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
