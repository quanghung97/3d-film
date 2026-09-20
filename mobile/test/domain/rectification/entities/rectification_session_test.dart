import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_status.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';

void main() {
  group('RectificationFreeSwapCountdownX.freeSwapRemaining', () {
    const base = RectificationSession(
      id: 'session-1',
      status: RectificationStatus.applied,
      isFirst: true,
      timeRangeLimit: TimeWindow(start: '10:00', end: '14:00'),
      questionCount: 4,
      proposedTimes: [],
      messages: [],
    );

    test('renders whole days plus the remaining hours (G-05 hour '
        'granularity)', () {
      final now = DateTime(2026, 1, 1, 9);
      final session = base.copyWith(
        freeSwapUntil: now.add(const Duration(days: 1, hours: 14, minutes: 5)),
      );

      expect(session.freeSwapRemaining(now), (days: 1, hours: 14));
    });

    test('rounds down within the current hour bucket', () {
      final now = DateTime(2026, 1, 1, 9);
      final session = base.copyWith(
        freeSwapUntil: now.add(const Duration(hours: 3, minutes: 59)),
      );

      expect(session.freeSwapRemaining(now), (days: 0, hours: 3));
    });

    test('clamps an already-expired window to zero instead of a negative '
        'duration', () {
      final now = DateTime(2026, 1, 3);
      final session = base.copyWith(
        freeSwapUntil: now.subtract(const Duration(hours: 5)),
      );

      expect(session.freeSwapRemaining(now), (days: 0, hours: 0));
    });

    test('is null when no free-swap window has started yet', () {
      expect(base.freeSwapRemaining(DateTime(2026)), isNull);
    });
  });

  group('RectificationFreeSwapCountdownX.freeSwapDaysRemaining', () {
    const base = RectificationSession(
      id: 'session-1',
      status: RectificationStatus.applied,
      isFirst: true,
      timeRangeLimit: TimeWindow(start: '10:00', end: '14:00'),
      questionCount: 4,
      proposedTimes: [],
      messages: [],
    );

    test('rounds up a partial day so the final day still reads "1", not "0" '
        '(the window is still free with under 24h left)', () {
      final now = DateTime(2026, 1, 1, 9);
      final session = base.copyWith(
        freeSwapUntil: now.add(const Duration(hours: 5)),
      );

      expect(session.freeSwapDaysRemaining(now), 1);
    });

    test('rounds a whole-plus-partial duration up to the next day', () {
      final now = DateTime(2026, 1, 1, 9);
      final session = base.copyWith(
        freeSwapUntil: now.add(const Duration(days: 1, hours: 14)),
      );

      expect(session.freeSwapDaysRemaining(now), 2);
    });

    test('an exact whole-day remainder needs no rounding', () {
      final now = DateTime(2026, 1, 1, 9);
      final session = base.copyWith(
        freeSwapUntil: now.add(const Duration(days: 2)),
      );

      expect(session.freeSwapDaysRemaining(now), 2);
    });

    test('clamps an already-expired window to zero', () {
      final now = DateTime(2026, 1, 3);
      final session = base.copyWith(
        freeSwapUntil: now.subtract(const Duration(hours: 5)),
      );

      expect(session.freeSwapDaysRemaining(now), 0);
    });

    test('is null when no free-swap window has started yet', () {
      expect(base.freeSwapDaysRemaining(DateTime(2026)), isNull);
    });
  });
}
