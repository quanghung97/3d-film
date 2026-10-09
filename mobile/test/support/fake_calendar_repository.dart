import 'dart:async';

import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/calendar/i_calendar_repository.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

typedef MuhurtaCall = ({
  DateTime day,
  MuhurtaPurpose purpose,
  AstrologyMode mode,
  double latitude,
  double longitude,
  String timezone,
});

/// Answers one window per read, identified by its purpose and day.
final class FakeCalendarRepository implements ICalendarRepository {
  final calls = <MuhurtaCall>[];
  bool fail = false;

  /// Holds every answer until [release], for out-of-order assertions.
  bool hold = false;
  final _held = <void Function()>[];

  void release() {
    hold = false;
    for (final answer in List.of(_held)) {
      answer();
    }
    _held.clear();
  }

  @override
  Future<List<CalendarTimeWindow>> loadMuhurta({
    required DateTime day,
    required MuhurtaPurpose purpose,
    required AstrologyMode mode,
    required double latitude,
    required double longitude,
    required String timezone,
  }) => guardFailure(() async {
    calls.add((
      day: day,
      purpose: purpose,
      mode: mode,
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    ));
    if (hold) {
      final released = Completer<void>();
      _held.add(released.complete);
      await released.future;
    }
    if (fail) throw ApiException.customError(errorMessage: 'engine down');
    final stamp = day.toYYYYMMDD();
    return [
      CalendarTimeWindow(
        id: '${purpose.name}-$stamp',
        start: DateTime(day.year, day.month, day.day, 10, 55),
        end: DateTime(day.year, day.month, day.day, 11, 55),
        polarity: CalendarWindowPolarity.lucky,
        description: 'Good for ${purpose.name}.',
      ),
    ];
  });
}
