import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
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

      cubit.show(
        day: DateTime(2026, 10, 14, 18, 30),
        user: _user,
        languageCode: 'en',
      );
      expect(cubit.state.selectedWindows, isNull);
      await settle();

      expect(cubit.state.purpose, MuhurtaPurpose.fallback);
      expect(cubit.state.day, day);
      expect(cubit.state.selectedWindows?.single.id, 'finance-2026-10-14');
      expect(repository.calls.single, (
        day: day,
        purpose: MuhurtaPurpose.fallback,
        mode: AstrologyMode.western,
        languageCode: 'en',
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

    cubit.show(
      day: day,
      user: _user.copyWith(timezone: null),
      languageCode: 'en',
    );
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
      languageCode: 'en',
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

      cubit.show(day: day, user: _user, languageCode: 'en');
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.property);
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.fallback);
      cubit.purposeSelected(MuhurtaPurpose.property);
      cubit.show(day: day, user: _user, languageCode: 'en');
      // Shown at once, before any read could answer.
      expect(cubit.state.selectedWindows?.single.id, 'property-2026-10-14');
      await settle();

      expect(repository.calls.map((call) => call.purpose), [
        MuhurtaPurpose.fallback,
        MuhurtaPurpose.property,
      ]);
    },
  );

  test('same-language shows deduplicate pending and completed reads', () async {
    final repository = FakeCalendarRepository()..hold = true;
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user, languageCode: 'vi');
    cubit.show(day: day, user: _user, languageCode: 'vi');
    await settle();
    expect(repository.calls, hasLength(1));
    expect(repository.calls.single.languageCode, 'vi');
    repository.release();
    await settle();
    cubit.show(day: day, user: _user, languageCode: 'vi');
    await settle();

    expect(repository.calls, hasLength(1));
    expect(cubit.state.selectedWindows, isNotEmpty);
  });

  test('EN to VI to EN clears cached purposes and reads fresh hours', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    cubit.purposeSelected(MuhurtaPurpose.property);
    await settle();
    for (final language in ['vi', 'en']) {
      cubit.show(day: day, user: _user, languageCode: language);
      expect(cubit.state.windows, isEmpty);
      await settle();
      expect(cubit.state.windows.keys, [MuhurtaPurpose.property]);
      cubit.purposeSelected(MuhurtaPurpose.fallback);
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.property);
    }

    expect(repository.calls.map((call) => call.languageCode), [
      'en',
      'en',
      'vi',
      'vi',
      'en',
      'en',
    ]);
  });

  test(
    'old-language success cannot replace the current-language hours',
    () async {
      final oldWindows = <CalendarTimeWindow>[
        CalendarTimeWindow(
          id: 'old-en',
          start: day.add(const Duration(hours: 10)),
          end: day.add(const Duration(hours: 11)),
          polarity: CalendarWindowPolarity.lucky,
          description: 'English hours',
        ),
      ];
      final newWindows = <CalendarTimeWindow>[
        CalendarTimeWindow(
          id: 'current-vi',
          start: day.add(const Duration(hours: 10)),
          end: day.add(const Duration(hours: 11)),
          polarity: CalendarWindowPolarity.lucky,
          description: 'Vietnamese hours',
        ),
      ];
      final repository = FakeCalendarRepository()
        ..hold = true
        ..windows = oldWindows;
      final cubit = CalendarMuhurtaCubit(
        repository,
        FakeLocationManager(testCoordinate()),
      );
      addTearDown(cubit.close);
      cubit.show(day: day, user: _user, languageCode: 'en');
      await settle();
      repository
        ..hold = false
        ..windows = newWindows;
      cubit.show(day: day, user: _user, languageCode: 'vi');
      await settle();
      expect(cubit.state.selectedWindows?.single.id, 'current-vi');

      repository.release();
      await settle();
      expect(cubit.state.selectedWindows?.single.id, 'current-vi');
      expect(repository.calls.map((call) => call.languageCode), ['en', 'vi']);
    },
  );

  test('a new day drops the cache and reads only the selected chip', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    cubit.purposeSelected(MuhurtaPurpose.business);
    await settle();

    cubit.show(day: DateTime(2026, 10, 15), user: _user, languageCode: 'en');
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

    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    cubit.show(day: DateTime(2026, 10, 15), user: _user, languageCode: 'en');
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

    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    cubit.show(
      day: day,
      user: _user.copyWith(mode: AstrologyMode.vedic),
      languageCode: 'en',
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

      cubit.show(day: day, user: _user, languageCode: 'en');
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
      languageCode: 'en',
    );
    await settle();

    expect(repository.calls, isEmpty);
    expect(cubit.state.selectedFailure, CalendarMuhurtaFailure.noLocation);
  });

  test(
    'refresh clears cached purposes and waits for the selected hours',
    () async {
      final repository = FakeCalendarRepository();
      final cubit = CalendarMuhurtaCubit(
        repository,
        FakeLocationManager(testCoordinate()),
      );
      addTearDown(cubit.close);
      cubit.show(day: day, user: _user, languageCode: 'en');
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.weddings);
      await settle();
      repository.hold = true;
      var finished = false;
      final refresh = cubit.refresh()..then((_) => finished = true);
      final duplicate = cubit.refresh();
      await settle();

      expect(repository.calls, hasLength(3));
      expect(repository.calls.last.purpose, MuhurtaPurpose.weddings);
      expect(cubit.state.windows, isEmpty);
      expect(cubit.state.day, day);
      expect(finished, isFalse);
      expect(identical(refresh, duplicate), isTrue);
      repository.release();
      await refresh;

      expect(finished, isTrue);
      expect(cubit.state.windows.keys, [MuhurtaPurpose.weddings]);
      cubit.purposeSelected(MuhurtaPurpose.fallback);
      await settle();
      expect(repository.calls, hasLength(4));
    },
  );

  test('a refresh for the old day cannot replace a newer day', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);
    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    repository.hold = true;
    final refresh = cubit.refresh();
    cubit.show(day: DateTime(2026, 10, 15), user: _user, languageCode: 'en');
    await settle();
    repository.release();
    await refresh;
    await settle();

    expect(cubit.state.day, DateTime(2026, 10, 15));
    expect(cubit.state.selectedWindows?.single.id, 'finance-2026-10-15');
  });

  test('refresh completes on failure and recovers on the next pull', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);
    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    repository.fail = true;
    await cubit.refresh();
    expect(cubit.state.selectedFailure, CalendarMuhurtaFailure.loadFailed);
    repository.fail = false;
    await cubit.refresh();
    expect(cubit.state.selectedFailure, isNull);
    expect(cubit.state.selectedWindows, isNotEmpty);
  });

  test('a failed chip stays failed until retried, then reads again', () async {
    final repository = FakeCalendarRepository()..fail = true;
    final cubit = CalendarMuhurtaCubit(
      repository,
      FakeLocationManager(testCoordinate()),
    );
    addTearDown(cubit.close);

    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    expect(cubit.state.selectedFailure, CalendarMuhurtaFailure.loadFailed);
    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    expect(repository.calls, hasLength(1));

    repository.fail = false;
    cubit.retry();
    expect(cubit.state.selectedFailure, isNull);
    await settle();

    expect(cubit.state.selectedWindows, hasLength(1));
    expect(repository.calls, hasLength(2));
  });
  for (final (name, changed) in [
    ('owner', _user.copyWith(id: 'u2')),
    ('timezone', _user.copyWith(timezone: 'UTC')),
    ('birth timezone', _user.copyWith(birthTimezone: 'UTC')),
    ('birth date', _user.copyWith(birthDate: DateTime(1995, 1, 2))),
    ('birth hour', _user.copyWith(birthHour: 7)),
    ('birth minute', _user.copyWith(birthMinute: 31)),
    ('birth coordinates', _user.copyWith(birthLatitude: 40)),
  ]) {
    test('same-day $name change drops all cached purposes', () async {
      final repository = FakeCalendarRepository();
      final cubit = CalendarMuhurtaCubit(repository, FakeLocationManager());
      addTearDown(cubit.close);
      cubit.show(day: day, user: _user, languageCode: 'en');
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.property);
      await settle();
      cubit.show(day: day, user: changed, languageCode: 'en');
      expect(cubit.state.windows, isEmpty);
      await settle();
      expect(repository.calls, hasLength(3));
      expect(cubit.state.windows.keys, [MuhurtaPurpose.property]);
      expect(repository.calls.last.timezone, changed.timezone);
      expect(repository.calls.last.latitude, changed.birthLatitude);
    });
  }

  test(
    'a stale location cannot dispatch or poison the current purpose cache',
    () async {
      final repository = FakeCalendarRepository();
      final location = _PendingLocation();
      final cubit = CalendarMuhurtaCubit(repository, location);
      addTearDown(cubit.close);
      cubit.show(day: day, user: _user, languageCode: 'en');
      cubit.show(
        day: day.add(const Duration(days: 1)),
        user: _user,
        languageCode: 'en',
      );
      expect(location.answers, hasLength(2));
      location.answers[1].complete(testCoordinate(latitude: 20));
      await settle();
      location.answers[0].complete(testCoordinate());
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.property);
      await settle();
      expect(repository.calls, hasLength(2));
      expect(repository.calls.map((call) => call.latitude), [20, 20]);
      expect(
        repository.calls.every(
          (call) => call.day == day.add(const Duration(days: 1)),
        ),
        isTrue,
      );
    },
  );

  test(
    'rapid purpose changes share the pending location for their context',
    () async {
      final repository = FakeCalendarRepository();
      final location = _PendingLocation();
      final cubit = CalendarMuhurtaCubit(repository, location);
      addTearDown(cubit.close);
      cubit.show(day: day, user: _user, languageCode: 'en');
      cubit.purposeSelected(MuhurtaPurpose.property);
      expect(location.answers, hasLength(1));
      location.answers.single.complete(testCoordinate(latitude: 21));
      await settle();
      expect(repository.calls, hasLength(2));
      expect(repository.calls.map((call) => call.latitude), [21, 21]);
    },
  );

  test('session revision invalidates even the same owner and day', () async {
    final repository = FakeCalendarRepository();
    final cubit = CalendarMuhurtaCubit(repository, FakeLocationManager());
    addTearDown(cubit.close);
    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    cubit.show(day: day, user: _user, languageCode: 'en', sessionRevision: 1);
    expect(cubit.state.windows, isEmpty);
    await settle();
    expect(repository.calls, hasLength(2));
  });

  test(
    'reset discards a pending owner lookup and ignores later updates',
    () async {
      final repository = FakeCalendarRepository();
      final location = _PendingLocation();
      final cubit = CalendarMuhurtaCubit(repository, location);
      addTearDown(cubit.close);
      cubit.show(day: day, user: _user, languageCode: 'en');
      cubit.reset();
      location.answers.single.complete(testCoordinate());
      await settle();
      expect(cubit.state.day, isNull);
      expect(cubit.state.windows, isEmpty);
      expect(repository.calls, isEmpty);
      await cubit.refresh();
      expect(location.answers, hasLength(1));
    },
  );

  test('a stale owner answer cannot replace the new owner windows', () async {
    final repository = FakeCalendarRepository()..hold = true;
    final cubit = CalendarMuhurtaCubit(repository, FakeLocationManager());
    addTearDown(cubit.close);
    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    repository.hold = false;
    repository.windows = [
      CalendarTimeWindow(
        id: 'new-owner',
        start: day,
        end: day,
        polarity: CalendarWindowPolarity.lucky,
        description: 'New owner',
      ),
    ];
    cubit.show(
      day: day,
      user: _user.copyWith(id: 'u2'),
      languageCode: 'en',
    );
    await settle();
    repository.release();
    await settle();
    expect(cubit.state.selectedWindows?.single.id, 'new-owner');
  });

  test('position updates keep cached hours until one user refresh', () async {
    final repository = FakeCalendarRepository();
    final location = _StreamingLocation();
    final cubit = CalendarMuhurtaCubit(repository, location);
    addTearDown(location.close);
    addTearDown(cubit.close);
    cubit.show(day: day, user: _user, languageCode: 'en');
    await settle();
    cubit.purposeSelected(MuhurtaPurpose.property);
    await settle();
    for (var latitude = 11; latitude <= 20; latitude++) {
      location.updates.add(testCoordinate(latitude: latitude.toDouble()));
    }
    await settle();
    expect(repository.calls, hasLength(2));
    expect(location.reads, 1);
    expect(cubit.state.windows, hasLength(2));

    location.coordinate = testCoordinate(latitude: 21);
    repository.hold = true;
    final refreshed = cubit.refresh();
    final duplicate = cubit.refresh();
    await settle();
    expect(identical(refreshed, duplicate), isTrue);
    expect(repository.calls, hasLength(3));
    expect(repository.calls.last.latitude, 21);
    expect(location.reads, 2);
    expect(cubit.state.windows, isEmpty);
    repository.release();
    await refreshed;
    expect(cubit.state.windows.keys, [MuhurtaPurpose.property]);
    cubit.purposeSelected(MuhurtaPurpose.fallback);
    await settle();
    expect(repository.calls, hasLength(4));
    expect(repository.calls.last.latitude, 21);
    expect(location.reads, 2);
  });

  test(
    'an old API answer cannot replace manually refreshed position',
    () async {
      final repository = FakeCalendarRepository();
      final location = _StreamingLocation();
      final cubit = CalendarMuhurtaCubit(repository, location);
      addTearDown(location.close);
      addTearDown(cubit.close);
      cubit.show(day: day, user: _user, languageCode: 'en');
      await settle();
      repository.hold = true;
      cubit.purposeSelected(MuhurtaPurpose.property);
      await settle();
      cubit.purposeSelected(MuhurtaPurpose.fallback);
      location.coordinate = testCoordinate(latitude: 21);
      repository.hold = false;
      repository.windows = [
        CalendarTimeWindow(
          id: 'new-place',
          start: day,
          end: day,
          polarity: CalendarWindowPolarity.lucky,
          description: 'New place',
        ),
      ];
      await cubit.refresh();
      repository.release();
      await settle();
      expect(cubit.state.windows.keys, [MuhurtaPurpose.fallback]);
      expect(cubit.state.selectedWindows?.single.id, 'new-place');
      expect(repository.calls.last.latitude, 21);
      expect(location.reads, 2);
    },
  );
}

final class _PendingLocation implements ILocationManager {
  final answers = <Completer<LocationCoordinate?>>[];

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<LocationCoordinate?> getLocationForMessage({String? ownerUserId}) {
    final answer = Completer<LocationCoordinate?>();
    answers.add(answer);
    return answer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _StreamingLocation implements ILocationManager {
  final updates = StreamController<LocationCoordinate>.broadcast();
  LocationCoordinate coordinate = testCoordinate();
  int reads = 0;

  Future<void> close() => updates.close();

  @override
  Stream<LocationCoordinate> get positionUpdates => updates.stream;

  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async {
    reads++;
    return coordinate;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
