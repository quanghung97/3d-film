import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/rectification/entities/birth_period.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';

void main() {
  group('BirthPeriodWindow', () {
    test('maps every chip to its non-overlapping local TimeWindow', () {
      expect(
        BirthPeriod.dawn.window,
        const TimeWindow(start: '04:00', end: '06:00'),
      );
      expect(
        BirthPeriod.morning.window,
        const TimeWindow(start: '06:00', end: '11:00'),
      );
      expect(
        BirthPeriod.noon.window,
        const TimeWindow(start: '11:00', end: '13:00'),
      );
      expect(
        BirthPeriod.afternoon.window,
        const TimeWindow(start: '13:00', end: '18:00'),
      );
      expect(
        BirthPeriod.evening.window,
        const TimeWindow(start: '18:00', end: '22:00'),
      );
      expect(
        BirthPeriod.lateNight.window,
        const TimeWindow(start: '22:00', end: '04:00'),
      );
    });

    test('lateNight wraps past midnight (start after end)', () {
      final window = BirthPeriod.lateNight.window;
      expect(window.start.compareTo(window.end) > 0, isTrue);
    });
  });
}
