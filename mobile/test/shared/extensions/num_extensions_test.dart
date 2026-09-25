import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

void main() {
  const en = Locale('en');
  const vi = Locale('vi');

  group('toLocalizedOrdinal', () {
    test('uses the right English suffix per final digit', () {
      const cases = <int, String>{
        1: '1st',
        2: '2nd',
        3: '3rd',
        4: '4th',
        5: '5th',
        7: '7th',
        8: '8th',
        9: '9th',
        10: '10th',
      };

      for (final entry in cases.entries) {
        expect(entry.key.toLocalizedOrdinal(locale: en), entry.value);
      }
    });

    test('teens take "th" despite their final digit', () {
      expect(11.toLocalizedOrdinal(locale: en), '11th');
      expect(12.toLocalizedOrdinal(locale: en), '12th');
      expect(13.toLocalizedOrdinal(locale: en), '13th');
    });

    test('suffixes resume past the teens', () {
      expect(21.toLocalizedOrdinal(locale: en), '21st');
      expect(22.toLocalizedOrdinal(locale: en), '22nd');
      expect(23.toLocalizedOrdinal(locale: en), '23rd');
      expect(111.toLocalizedOrdinal(locale: en), '111th');
    });

    test(
      'Vietnamese keeps the bare number, since "thứ" carries the ordinal',
      () {
        expect(3.toLocalizedOrdinal(locale: vi), '3');
        expect(7.toLocalizedOrdinal(locale: vi), '7');
      },
    );
  });

  group('toDegreesLabel', () {
    test('renders one decimal place with a trailing degree symbol', () {
      expect(1.3.toDegreesLabel, '1.3°');
      expect(2.5.toDegreesLabel, '2.5°');
    });

    test('rounds to one decimal place', () {
      expect(2.75.toDegreesLabel, '2.8°');
    });

    test('keeps a trailing .0 for a whole-degree orb', () {
      expect(4.0.toDegreesLabel, '4.0°');
    });
  });

  group('toCompactLabel', () {
    test('drops the trailing .0 for a whole-number double', () {
      expect(4.0.toCompactLabel, '4');
    });

    test('keeps the decimal for a fractional value', () {
      expect(0.5.toCompactLabel, '0.5');
    });

    test('renders an int identically to its whole-number double', () {
      expect(4.toCompactLabel, 4.0.toCompactLabel);
    });
  });
}
