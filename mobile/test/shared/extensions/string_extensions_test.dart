import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

void main() {
  group('String.toEndOfLocalDayFromYMD', () {
    test('parses a YYYY-MM-DD date into the last instant of that day, '
        'device-local', () {
      final result = '2026-03-05'.toEndOfLocalDayFromYMD();

      expect(result, DateTime(2026, 3, 5, 23, 59, 59, 999));
    });

    test('throws FormatException for a malformed date', () {
      expect(() => 'not-a-date'.toEndOfLocalDayFromYMD(), throwsFormatException);
    });
  });
}
