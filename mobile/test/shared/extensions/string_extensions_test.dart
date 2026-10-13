import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

void main() {
  test('nullable dates accept empty or malformed optional endpoints', () {
    for (final value in <String?>[null, '', ' ', 'not-a-date']) {
      expect(value.toDateTimeOrNull, isNull);
    }
    expect(
      '2026-12-02T07:00:00+07:00'.toDateTimeOrNull,
      DateTime.utc(2026, 12, 2),
    );
  });

  group('String.toEndOfLocalDayFromYMD', () {
    test('parses a YYYY-MM-DD date into the last instant of that day, '
        'device-local', () {
      final result = '2026-03-05'.toEndOfLocalDayFromYMD();

      expect(result, DateTime(2026, 3, 5, 23, 59, 59, 999));
    });

    test('throws FormatException for a malformed date', () {
      expect(
        () => 'not-a-date'.toEndOfLocalDayFromYMD(),
        throwsFormatException,
      );
    });
  });

  group('String.cutToLength', () {
    test('returns a string within the limit unchanged', () {
      expect('Mars in Leo'.cutToLength(11), 'Mars in Leo');
      expect(''.cutToLength(0), '');
    });

    test('cuts a longer string to the limit', () {
      expect('Mars in Leo'.cutToLength(4), 'Mars');
    });

    test('drops a surrogate pair the limit would split', () {
      // "🌙" is two UTF-16 code units; the limit falls between them.
      expect('ab🌙cd'.cutToLength(3), 'ab');
      expect('ab🌙cd'.cutToLength(4), 'ab🌙');
    });
  });
}
