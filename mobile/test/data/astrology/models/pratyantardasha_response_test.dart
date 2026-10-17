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

  test('retains exact single-locale and legacy bilingual meaning', () {
    for (final meaning in <Map<String, String>>[
      {'en': 'Plain text\nwith a second line.'},
      {'vi': '  **Tiểu vận**\n\n- Nội dung.  '},
      {'en': '# Minor period\n\nText.', 'vi': 'Tiểu vận.'},
    ]) {
      final response = PratyantardashaResponse.fromJson(
        _body([
          {..._row(), 'meaning': meaning},
        ]),
      );
      final item = response.pratyantardasas.single;
      expect(item.meaning, meaning);
      expect(item.toJson()['meaning'], meaning);
      expect(() => item.meaning!.clear(), throwsUnsupportedError);
      expect(response.toEntity().single.meaning, meaning);
      expect(
        response.toEntity().single.id,
        PratyantardashaResponse.fromJson(_body([_row()])).toEntity().single.id,
      );
    }
  });

  test('accepts absent, null and empty optional meaning', () {
    for (final fields in <Map<String, Object?>>[
      {},
      {'meaning': null},
      {'meaning': <String, String>{}},
    ]) {
      final response = PratyantardashaResponse.fromJson(
        _body([
          {..._row(), ...fields},
        ]),
      );
      expect(response.toEntity().single.meaning, fields['meaning']);
    }
  });

  test('copies decoded meaning into an unmodifiable minor period', () {
    final meaning = {'en': 'Original meaning'};
    final response = PratyantardashaResponse.fromJson(
      _body([
        {..._row(), 'meaning': meaning},
      ]),
    );
    final period = response.toEntity().single;
    meaning['en'] = 'Changed source';
    expect(period.meaning, {'en': 'Original meaning'});
    expect(() => period.meaning!.clear(), throwsUnsupportedError);
  });

  test('rejects non-string meaning instead of stringifying it', () {
    for (final meaning in <Object>[
      'not a map',
      {'en': 42},
      {'en': null},
      {'vi': <String>[]},
      {1: 'not a language key'},
    ]) {
      expect(
        () => PratyantardashaResponse.fromJson(
          _body([
            {..._row(), 'meaning': meaning},
          ]),
        ),
        throwsA(isA<TypeError>()),
        reason: 'invalid meaning: $meaning',
      );
    }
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
