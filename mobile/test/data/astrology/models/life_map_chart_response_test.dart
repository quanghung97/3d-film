import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';

void main() {
  test('maps the dedicated Life Map chart wrapper and preserves meaning', () {
    final response = LifeMapChartResponse.fromJson({
      'chartResult': {
        'mode': 'vedic',
        'houses': [
          {
            'house': 1,
            'sanskrit': 'Tanu',
            'meaning': 'Self',
            'sign': 'Leo',
            'houseLord': 'Sun',
            'planets': [],
            'aspectedBy': [],
          },
        ],
      },
    });

    final chart = response.toEntity() as VedicPartnerChartResult;
    expect(chart.houses!.single.meaning, 'Self');
  });

  test('maps a missing backend chart to a null entity', () {
    final response = LifeMapChartResponse.fromJson({'chartResult': null});

    expect(response.toEntity(), isNull);
  });
}
