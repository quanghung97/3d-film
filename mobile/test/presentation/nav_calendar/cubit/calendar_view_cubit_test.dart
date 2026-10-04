import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_view_cubit.dart';

/// What the Calendar tab is showing: its sub-tab, month and picked day.
void main() {
  final now = DateTime(2026, 10, 24, 9, 41);

  group('CalendarViewCubit', () {
    test('opens on Personalized Calendar at the current month, nothing '
        'picked', () {
      final cubit = CalendarViewCubit(now: now);
      addTearDown(cubit.close);

      expect(cubit.state.tab, CalendarTab.personalized);
      expect(cubit.state.month, DateTime(2026, 10));
      expect(cubit.state.selectedDay, isNull);
    });

    test('can open straight on the Journal sub-tab', () {
      final cubit = CalendarViewCubit(
        initialTab: CalendarTab.journal,
        now: now,
      );
      addTearDown(cubit.close);

      expect(cubit.state.tab, CalendarTab.journal);
    });

    test('switches sub-tabs without touching the month or the picked day', () {
      final cubit = CalendarViewCubit(now: now)
        ..dayTapped(DateTime(2026, 10, 14, 18));
      addTearDown(cubit.close);

      cubit.tabSelected(CalendarTab.journal);

      expect(cubit.state.tab, CalendarTab.journal);
      expect(cubit.state.month, DateTime(2026, 10));
      expect(cubit.state.selectedDay, DateTime(2026, 10, 14));
    });

    test('tapping a day picks it; tapping it again clears the pick', () {
      final cubit = CalendarViewCubit(now: now);
      addTearDown(cubit.close);

      cubit.dayTapped(DateTime(2026, 10, 14, 7, 30));
      expect(cubit.state.selectedDay, DateTime(2026, 10, 14));

      cubit.dayTapped(DateTime(2026, 10, 14));
      expect(cubit.state.selectedDay, isNull);
    });

    test('tapping another day moves the pick', () {
      final cubit = CalendarViewCubit(now: now)
        ..dayTapped(DateTime(2026, 10, 14));
      addTearDown(cubit.close);

      cubit.dayTapped(DateTime(2026, 10, 2));

      expect(cubit.state.selectedDay, DateTime(2026, 10, 2));
    });

    test('turning the month clears a pick that no longer shows', () {
      final cubit = CalendarViewCubit(now: now)
        ..dayTapped(DateTime(2026, 10, 14));
      addTearDown(cubit.close);

      cubit.monthChanged(1);
      expect(cubit.state.month, DateTime(2026, 11));
      expect(cubit.state.selectedDay, isNull);

      cubit.monthChanged(-2);
      expect(cubit.state.month, DateTime(2026, 9));
    });
  });
}
