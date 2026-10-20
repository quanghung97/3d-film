import 'dart:async';

import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/calendar/i_calendar_repository.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

typedef MuhurtaCall = ({
  DateTime day,
  MuhurtaPurpose purpose,
  AstrologyMode mode,
  String languageCode,
  double latitude,
  double longitude,
  String timezone,
});

typedef MonthCall = ({
  DateTime month,
  AstrologyMode mode,
  String languageCode,
  String? timezone,
});

/// Answers one window per read, identified by its purpose and day.
final class FakeCalendarRepository implements ICalendarRepository {
  final calls = <MuhurtaCall>[];
  bool fail = false;
  List<CalendarTimeWindow>? windows;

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
    String? languageCode,
  }) => guardFailure(() async {
    calls.add((
      day: day,
      purpose: purpose,
      mode: mode,
      languageCode: languageCode ?? 'en',
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    ));
    final answer = windows;
    final fails = fail;
    if (hold) {
      final released = Completer<void>();
      _held.add(released.complete);
      await released.future;
    }
    if (fails) throw ApiException.customError(errorMessage: 'engine down');
    if (answer != null) return answer;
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

  /// Every month read, in order.
  final monthCalls = <MonthCall>[];

  /// What the next month reads answer with.
  List<CalendarDaySummary> monthDays = const [];

  /// Fails every month read when set.
  bool failMonth = false;

  /// Holds month answers until [releaseMonths].
  bool holdMonth = false;
  final _heldMonths = <void Function()>[];

  void releaseMonths() {
    holdMonth = false;
    for (final answer in List.of(_heldMonths)) {
      answer();
    }
    _heldMonths.clear();
  }

  @override
  Future<List<CalendarDaySummary>> loadMonth({
    required DateTime month,
    required AstrologyMode mode,
    required String languageCode,
    String? timezone,
  }) => guardFailure(() async {
    monthCalls.add((
      month: month,
      mode: mode,
      languageCode: languageCode,
      timezone: timezone,
    ));
    final answer = monthDays;
    final fails = failMonth;
    if (holdMonth) {
      final released = Completer<void>();
      _heldMonths.add(released.complete);
      await released.future;
    }
    if (fails) throw ApiException.customError(errorMessage: 'engine down');
    return answer;
  });
}
