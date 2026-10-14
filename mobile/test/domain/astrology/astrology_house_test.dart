import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_house.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_basic_info_response.dart';

void main() {
  test('all twelve numeric house IDs round-trip through generated JSON', () {
    for (var number = 1; number <= 12; number++) {
      final item = LifeMapHouseInfoItem.fromJson({
        'id': number,
        'name': 'House $number',
        'meaning': 'API prose',
      });
      expect(item.id, AstrologyHouse.fromNumber(number));
      expect(item.toJson()['id'], number);
    }
    expect(
      LifeMapHouseInfoItem.fromJson({
        'id': 99,
        'name': 'Unknown',
        'meaning': 'Unknown',
      }).id,
      AstrologyHouse.unknown,
    );
  });

  test('fromNumber maps 1..12 and everything else to unknown', () {
    for (var n = 1; n <= 12; n++) {
      expect(AstrologyHouse.fromNumber(n).number, n);
    }
    expect(AstrologyHouse.fromNumber(0), AstrologyHouse.unknown);
    expect(AstrologyHouse.fromNumber(13), AstrologyHouse.unknown);
    expect(AstrologyHouse.fromNumber(null), AstrologyHouse.unknown);
    expect(AstrologyHouse.unknown.number, isNull);
  });
}
