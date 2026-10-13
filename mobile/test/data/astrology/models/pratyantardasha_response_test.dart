import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';

Map<String, dynamic> _body(List<Object?> rows) => {'pratyantardasas': rows};

Map<String, Object?> _row({
  Object? planet = 'Mercury',
  Object? startDate = '2026-05-09',
  Object? endDate = '2026-09-01',
}) => {'planet': planet, 'startDate': startDate, 'endDate': endDate};

void main() {
  test('decodes typed planets and calendar-date strings', () {
    final response = PratyantardashaResponse.fromJson(_body([_row()]));
    final item = response.pratyantardasas.single;
    expect(item.planet, AstrologyPlanet.mercury);
    expect(item.startDate, '2026-05-09');
    expect(item.endDate, '2026-09-01');
    expect(response.toEntity().single.end, DateTime.utc(2026, 9));
  });

  test('normalizes North Node and South Node aliases at the boundary', () {
    final response = PratyantardashaResponse.fromJson(
      _body([_row(planet: 'North Node'), _row(planet: 'South Node')]),
    );
    expect(response.pratyantardasas.map((e) => e.planet), [
      AstrologyPlanet.rahu,
      AstrologyPlanet.ketu,
    ]);
  });

  test('rejects an unknown planet', () {
    expect(
      () => PratyantardashaResponse.fromJson(_body([_row(planet: 'Chiron')])),
      throwsA(anything),
    );
  });

  test('rejects missing or null fields', () {
    for (final key in ['planet', 'startDate', 'endDate']) {
      final row = _row()..remove(key);
      expect(
        () => PratyantardashaResponse.fromJson(_body([row])),
        throwsA(anything),
        reason: 'missing $key',
      );
      final nulled = _row()..[key] = null;
      expect(
        () => PratyantardashaResponse.fromJson(_body([nulled])),
        throwsA(anything),
        reason: 'null $key',
      );
    }
    expect(() => PratyantardashaResponse.fromJson({}), throwsA(anything));
  });
}
