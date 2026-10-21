import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:lifelight/shared/enums/astrology_tag.dart';

import '../../../support/fake_calendar_repository.dart';

const _user = UserEntity(
  id: 'u1',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  mode: AstrologyMode.western,
  timezone: 'Asia/Tokyo',
  birthTimezone: 'Asia/Ho_Chi_Minh',
);

final _oct = DateTime(2026, 10);
final _nov = DateTime(2026, 11);
final _days = [_summary(DateTime(2026, 10), AstrologyTag.caution)];

void main() {
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  late FakeCalendarRepository repository;
  late CalendarMonthCubit cubit;

  setUp(() {
    repository = FakeCalendarRepository()..monthDays = _days;
    cubit = CalendarMonthCubit(repository);
    addTearDown(cubit.close);
  });

  void show({
    DateTime? month,
    UserEntity user = _user,
    String language = 'en',
    int revision = 0,
  }) => cubit.show(
    month: month ?? _oct,
    user: user,
    languageCode: language,
    sessionRevision: revision,
  );

  test('starts initial and empty', () {
    expect(cubit.state.status, CalendarMonthStatus.initial);
    expect(cubit.state.days, isEmpty);
    expect(cubit.state.month, isNull);
  });

  test('loads the normalized month with the captured context', () async {
    show(month: DateTime(2026, 10, 14, 18));
    expect(cubit.state.status, CalendarMonthStatus.loading);
    expect(cubit.state.month, _oct);
    await settle();

    expect(cubit.state.status, CalendarMonthStatus.loaded);
    expect(cubit.state.days, _days);
    expect(repository.monthCalls.single, (
      month: _oct,
      mode: AstrologyMode.western,
      languageCode: 'en',
      timezone: 'Asia/Tokyo',
    ));
    expect(repository.calls, isEmpty);
  });

  test('an empty month is loaded, not failed', () async {
    repository.monthDays = const [];
    show();
    await settle();

    expect(cubit.state.status, CalendarMonthStatus.loaded);
    expect(cubit.state.days, isEmpty);
  });

  test('timezone falls back to birth, then to none', () async {
    show(user: _user.copyWith(timezone: ' '));
    await settle();
    show(user: _user.copyWith(timezone: null, birthTimezone: null));
    await settle();

    expect(repository.monthCalls.map((c) => c.timezone), [
      'Asia/Ho_Chi_Minh',
      null,
    ]);
  });

  test('same loaded key does not read again', () async {
    show();
    await settle();
    show();
    await settle();

    expect(repository.monthCalls, hasLength(1));
    expect(cubit.state.status, CalendarMonthStatus.loaded);
  });

  test('same pending key coalesces into one read', () async {
    repository.holdMonth = true;
    show();
    show();
    await settle();
    repository.releaseMonths();
    await settle();

    expect(repository.monthCalls, hasLength(1));
    expect(cubit.state.status, CalendarMonthStatus.loaded);
  });

  test('failure shows failed and retry reads the same key again', () async {
    repository.failMonth = true;
    show();
    await settle();
    expect(cubit.state.status, CalendarMonthStatus.failed);
    expect(cubit.state.days, isEmpty);

    show();
    await settle();
    expect(repository.monthCalls, hasLength(1), reason: 'show is not a retry');

    repository.failMonth = false;
    cubit.retry();
    expect(cubit.state.status, CalendarMonthStatus.loading);
    await settle();

    expect(repository.monthCalls, hasLength(2));
    expect(cubit.state.status, CalendarMonthStatus.loaded);
    expect(cubit.state.days, _days);
  });

  test(
    'refresh reloads the shown month and coalesces pending requests',
    () async {
      show();
      await settle();
      repository
        ..holdMonth = true
        ..monthDays = const [];
      var finished = false;
      final refresh = cubit.refresh()..then((_) => finished = true);
      final duplicate = cubit.refresh();
      await settle();

      expect(repository.monthCalls, hasLength(2));
      expect(cubit.state.status, CalendarMonthStatus.loading);
      expect(finished, isFalse);
      expect(identical(refresh, duplicate), isTrue);
      repository.releaseMonths();
      await refresh;

      expect(finished, isTrue);
      expect(cubit.state.status, CalendarMonthStatus.loaded);
      expect(cubit.state.days, isEmpty);
    },
  );

  test('a refreshed answer cannot overwrite a newly selected month', () async {
    show();
    await settle();
    repository.holdMonth = true;
    final refresh = cubit.refresh();
    repository.monthDays = const [];
    show(month: _nov);
    repository.releaseMonths();
    await refresh;
    await settle();

    expect(cubit.state.month, _nov);
    expect(cubit.state.days, isEmpty);
    expect(cubit.state.status, CalendarMonthStatus.loaded);
  });

  test(
    'refresh completes on failure and can recover on the next pull',
    () async {
      show();
      await settle();
      repository.failMonth = true;
      await cubit.refresh();
      expect(cubit.state.status, CalendarMonthStatus.failed);
      repository.failMonth = false;
      await cubit.refresh();
      expect(cubit.state.status, CalendarMonthStatus.loaded);
      expect(repository.monthCalls, hasLength(3));
    },
  );

  test('refresh before show or after reset reads nothing', () async {
    await cubit.refresh();
    expect(repository.monthCalls, isEmpty);
    show();
    await settle();
    cubit.reset();
    await cubit.refresh();
    expect(repository.monthCalls, hasLength(1));
    expect(cubit.state.status, CalendarMonthStatus.initial);
  });

  test('retry does nothing unless failed', () async {
    show();
    await settle();
    cubit.retry();
    await settle();

    expect(repository.monthCalls, hasLength(1));
  });

  for (final (name, change) in <(String, void Function())>[
    ('month', () => show(month: _nov)),
    ('mode', () => show(user: _user.copyWith(mode: AstrologyMode.vedic))),
    ('language', () => show(language: 'vi')),
    ('timezone', () => show(user: _user.copyWith(timezone: 'UTC'))),
    ('owner', () => show(user: _user.copyWith(id: 'u2'))),
    ('session revision', () => show(revision: 1)),
    ('birth inputs', () => show(user: _user.copyWith(birthHour: 7))),
  ]) {
    test('a changed $name clears old data and starts fresh', () async {
      show();
      await settle();
      expect(cubit.state.days, _days);

      repository.monthDays = const [];
      change();
      expect(cubit.state.status, CalendarMonthStatus.loading);
      expect(cubit.state.days, isEmpty);
      await settle();

      expect(repository.monthCalls, hasLength(2));
      expect(cubit.state.status, CalendarMonthStatus.loaded);
    });
  }

  test('a stale answer for the old key is dropped', () async {
    repository.holdMonth = true;
    show();
    repository.monthDays = const [];
    show(month: _nov);
    await settle();
    repository.releaseMonths();
    await settle();

    expect(repository.monthCalls, hasLength(2));
    expect(cubit.state.month, _nov);
    expect(cubit.state.status, CalendarMonthStatus.loaded);
    expect(cubit.state.days, isEmpty);
  });

  test(
    'stale answer cannot overwrite or clear the newer pending read',
    () async {
      repository.holdMonth = true;
      show(); // A, answers with _days
      await settle();
      repository.monthDays = [
        _summary(DateTime(2026, 11), AstrologyTag.neutral),
      ];
      show(month: _nov); // B
      await settle();
      expect(repository.monthCalls, hasLength(2));

      repository.releaseMonths();
      await settle();

      expect(cubit.state.month, _nov);
      expect(cubit.state.days.single.dayTags.single.tag, AstrologyTag.neutral);
      show(month: _nov);
      await settle();
      expect(repository.monthCalls, hasLength(2), reason: 'B is loaded');
    },
  );

  test('A to B to A refetches A and ignores both older answers', () async {
    repository.holdMonth = true;
    show();
    await settle();
    show(month: _nov);
    await settle();
    show();
    await settle();

    expect(repository.monthCalls, hasLength(3));
    repository.releaseMonths();
    await settle();

    expect(cubit.state.month, _oct);
    expect(cubit.state.status, CalendarMonthStatus.loaded);
    show();
    await settle();
    expect(repository.monthCalls, hasLength(3), reason: 'A is loaded');
  });

  test('a stale failure does not mark the new key failed', () async {
    repository.holdMonth = true;
    repository.failMonth = true;
    show();
    await settle();
    repository.failMonth = false;
    show(month: _nov);
    await settle();
    repository.releaseMonths();
    await settle();

    expect(cubit.state.month, _nov);
    expect(cubit.state.status, CalendarMonthStatus.loaded);
  });

  test('closing mid-read emits nothing and does not throw', () async {
    repository.holdMonth = true;
    show();
    await settle();
    await cubit.close();
    repository.releaseMonths();
    await settle();

    expect(cubit.isClosed, isTrue);
  });

  test('reset clears loaded data and the same key can load again', () async {
    show();
    await settle();
    expect(cubit.state.status, CalendarMonthStatus.loaded);

    cubit.reset();
    expect(cubit.state, const CalendarMonthState());

    show();
    expect(cubit.state.status, CalendarMonthStatus.loading);
    await settle();
    expect(repository.monthCalls, hasLength(2));
    expect(cubit.state.days, _days);
  });

  test('a read answered after reset cannot emit', () async {
    repository.holdMonth = true;
    show();
    await settle();

    cubit.reset();
    repository.releaseMonths();
    await settle();

    expect(cubit.state, const CalendarMonthState());
  });

  test('a late answer from before reset cannot hide the new read', () async {
    repository.holdMonth = true;
    show();
    await settle();
    cubit.reset();
    show();
    await settle();
    expect(repository.monthCalls, hasLength(2));

    repository.releaseMonths();
    await settle();

    expect(cubit.state.status, CalendarMonthStatus.loaded);
    show();
    await settle();
    expect(repository.monthCalls, hasLength(2));
  });
}

CalendarDaySummary _summary(DateTime date, AstrologyTag tag) =>
    CalendarDaySummary(
      date: date,
      dayTags: [
        CalendarDayTagPeriod(
          tag: tag,
          startTime: '00:00:00',
          endTime: '24:00:00',
          startAt: DateTime.utc(
            date.year,
            date.month,
            date.day,
          ).toIso8601String(),
          endAt: DateTime.utc(
            date.year,
            date.month,
            date.day + 1,
          ).toIso8601String(),
        ),
      ],
      personalPeriods: const [],
    );
