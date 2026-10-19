import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';

import '../../../support/conversation_location_test_doubles.dart';
import '../../../support/fake_calendar_repository.dart';

const _user = UserEntity(
  id: 'u1',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  mode: AstrologyMode.western,
  timezone: 'Asia/Tokyo',
  birthTimezone: 'Asia/Ho_Chi_Minh',
  birthLatitude: 18.66,
  birthLongitude: 105.8,
);

void main() {
  final day = DateTime(2026, 10, 14);

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test(
    'opens on the fallback purpose and reads it for the shown day',
    () async {
      final repository = FakeCalendarRepository();
      final cubit = CalendarMuhurtaCubit(
        repository,
        FakeLocationManager(testCoordinate(latitude: 21, longitude: 105.8)),
      );
      addTearDown(cubit.close);

      cubit.show(day: DateTime(2026, 10, 14, 18, 30), user: _user);
      expect(cubit.state.selectedWindows, isNull);
      await settle();

      expect(cubit.state.purpose, MuhurtaPurpose.fallback);
      expect(cubit.state.day, day);
      expect(cubit.state.selectedWindows?.single.id, 'finance-2026-10-14');
      expect(repository.calls.single, (
        day: day,
        purpose: MuhurtaPurpose.fallback,
        mode: AstrologyMode.western,
        latitude: 21.0,
        longitude: 105.8,
        timezone: 'Asia/Tokyo',
      ));
    },
  );

  test('falls back to the birth timezone when the account has none', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user.copyWith(timezone: null));
    await settle();

    expect(repository.calls.single.timezone, 'Asia/Ho_Chi_Minh');
  });

  test('without any timezone nothing is read and the chip says why', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(
      day: day,
      user: _user.copyWith(timezone: null, birthTimezone: null),
    );
    await settle();

    expect(repository.calls, isEmpty);
    expect(cubit.state.selectedFailure, CalendarMuhurtaFailure.noLocation);
  });

  test(
    'switching back to a chip read today shows it without reading again',
    () async {
      final repository = FakeCalendarRepository();
      final cubit = CalendarMuhurtaCubit(
        repository,
        FakeLocationManager(testCoordinate()),
      );
      addTearDown(cubit.close);

      cubit.show(day: day, user: _user);
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.property);
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.fallback);
      cubit.purposeSelected(MuhurtaPurpose.property);
      cubit.show(day: day, user: _user);
      // Shown at once, before any read could answer.
      expect(cubit.state.selectedWindows?.single.id, 'property-2026-10-14');
      await settle();

      expect(repository.calls.map((call) => call.purpose), [
        MuhurtaPurpose.fallback,
        MuhurtaPurpose.property,
      ]);
    },
  );

  test('a new day drops the cache and reads only the selected chip', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user);
    await settle();
    cubit.purposeSelected(MuhurtaPurpose.business);
    await settle();

    cubit.show(day: DateTime(2026, 10, 15), user: _user);
    expect(cubit.state.windows, isEmpty);
    await settle();

    expect(cubit.state.purpose, MuhurtaPurpose.business);
    expect(cubit.state.windows.keys, [MuhurtaPurpose.business]);
    expect(cubit.state.selectedWindows?.single.id, 'business-2026-10-15');
    expect(repository.calls, hasLength(3));
  });

  test('an answer for a day already left is dropped', () async {
    final repository = FakeCalendarRepository()..hold = true;
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user);
    await settle();
    cubit.show(day: DateTime(2026, 10, 15), user: _user);
    await settle();
    repository.release();
    await settle();

    expect(cubit.state.windows.keys, [MuhurtaPurpose.fallback]);
    expect(cubit.state.selectedWindows?.single.id, 'finance-2026-10-15');
  });

  test('a new astrology mode reads the same day again', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user);
    await settle();
    cubit.show(
      day: day,
      user: _user.copyWith(mode: AstrologyMode.vedic),
    );
    await settle();

    expect(repository.calls.map((call) => call.mode), [
      AstrologyMode.western,
      AstrologyMode.vedic,
    ]);
  });

  test(
    'falls back to the birthplace when the device has no position',
    () async {
      final repository = FakeCalendarRepository();
      final cubit = CalendarMuhurtaCubit(repository, FakeLocationManager());
      addTearDown(cubit.close);

      cubit.show(day: day, user: _user);
      await settle();

      expect(repository.calls.single.latitude, 18.66);
      expect(repository.calls.single.longitude, 105.8);
    },
  );

  test('without any position nothing is read and the chip says why', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(repository, FakeLocationManager());
    addTearDown(cubit.close);

    cubit.show(
      day: day,
      user: _user.copyWith(birthLatitude: null, birthLongitude: null),
    );
    await settle();

    expect(repository.calls, isEmpty);
    expect(cubit.state.selectedFailure, CalendarMuhurtaFailure.noLocation);
  });

  test('a failed chip stays failed until retried, then reads again', () async {
    final repository = FakeCalendarRepository()..fail = true;
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user);
    await settle();
    expect(cubit.state.selectedFailure, CalendarMuhurtaFailure.loadFailed);
    cubit.show(day: day, user: _user);
    await settle();
    expect(repository.calls, hasLength(1));

    repository.fail = false;
    cubit.retry();
    expect(cubit.state.selectedFailure, isNull);
    await settle();

    expect(cubit.state.selectedWindows, hasLength(1));
    expect(repository.calls, hasLength(2));
  });
}
