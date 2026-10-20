import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/logging/app_talker.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/domain/calendar/i_calendar_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';

/// Where the month overview's read stands.
enum CalendarMonthStatus {
  /// [CalendarMonthCubit.show] has not been called yet.
  initial,

  /// The shown month is being read.
  loading,

  /// The shown month was read; [CalendarMonthState.days] may be empty.
  loaded,

  /// The read failed; [CalendarMonthCubit.retry] reads it again.
  failed,
}

@immutable
class CalendarMonthState {
  const CalendarMonthState({
    this.status = CalendarMonthStatus.initial,
    this.month,
    this.days = const [],
  });

  final CalendarMonthStatus status;

  /// The shown month's first day at local midnight; null before `show`.
  final DateTime? month;

  /// The month's summaries; empty until [CalendarMonthStatus.loaded].
  final List<CalendarDaySummary> days;

  @override
  bool operator ==(Object other) =>
      other is CalendarMonthState &&
      other.status == status &&
      other.month == month &&
      listEquals(other.days, days);

  @override
  int get hashCode => Object.hash(status, month, Object.hashAll(days));
}

/// Owns the Personalized Calendar's month overview: one snapshot for the
/// shown month and at most one pending read for it. No cache beyond that, so
/// going from month A to B and back to A reads A again.
///
/// A read is identified by the whole request context (month, mode, language,
/// effective timezone, account, session revision and birth inputs). Showing
/// the same context again neither re-reads nor restarts a pending read; any
/// change drops the old data and starts a fresh read, and answers for an
/// older context are ignored. Needs no device location.
///
/// `@injectable` (factory), resolved at the Home route composition boundary
/// and provided by the shell, so the loaded month outlives tab switches.
@injectable
class CalendarMonthCubit extends Cubit<CalendarMonthState> {
  CalendarMonthCubit(this._repository) : super(const CalendarMonthState());

  final ICalendarRepository _repository;

  Object? _key;

  /// Identifies the current read; an older answer finds it changed.
  int _generation = 0;

  /// The request in flight for the current context, if any.
  Future<void>? _pending;
  late _MonthRequest _request;

  /// Shows [month] (any day within it) for [user] in [languageCode].
  ///
  /// [sessionRevision] is the caller's counter for the signed-in session;
  /// bump it to force a fresh read for the same account.
  void show({
    required DateTime month,
    required UserEntity user,
    required String languageCode,
    int sessionRevision = 0,
  }) {
    final first = DateTime(month.year, month.month);
    final timezone = _timezoneFor(user);
    final key = (
      first,
      user.astrologyMode,
      languageCode,
      timezone,
      user.id,
      sessionRevision,
      user.birthDate,
      user.birthHour,
      user.birthMinute,
      user.birthTimeKnowledge,
      user.birthLatitude,
      user.birthLongitude,
      user.birthTimezone,
    );
    if (key == _key) return;
    _key = key;
    _generation++;
    _request = (
      month: first,
      mode: user.astrologyMode,
      languageCode: languageCode,
      timezone: timezone,
    );
    emit(CalendarMonthState(status: CalendarMonthStatus.loading, month: first));
    _pending = _load();
  }

  /// Forgets the month, its data and any pending read, e.g. on sign-out.
  void reset() {
    _key = null;
    _generation++;
    _pending = null;
    emit(const CalendarMonthState());
  }

  /// Reads the shown month again after a failure.
  void retry() {
    if (state.status != CalendarMonthStatus.failed) return;
    refresh();
  }

  /// Reads the shown month again, joining an existing read if one is pending.
  Future<void> refresh() {
    if (isClosed || _key == null) return Future.value();
    if (_pending case final pending?) return pending;
    _generation++;
    emit(
      CalendarMonthState(
        status: CalendarMonthStatus.loading,
        month: state.month,
      ),
    );
    return _pending = _load();
  }

  Future<void> _load() async {
    final generation = _generation;
    final request = _request;
    CalendarMonthState? next;
    try {
      final days = await _repository.loadMonth(
        month: request.month,
        mode: request.mode,
        languageCode: request.languageCode,
        timezone: request.timezone,
      );
      next = CalendarMonthState(
        status: CalendarMonthStatus.loaded,
        month: request.month,
        days: days,
      );
    } on AppFailure catch (e) {
      if (!e.isCancelled) appTalker.error(e.toString());
      next = CalendarMonthState(
        status: CalendarMonthStatus.failed,
        month: request.month,
      );
    } finally {
      if (generation == _generation) _pending = null;
    }
    if (isClosed || generation != _generation) return;
    emit(next);
  }

  /// The zone the reader lives in now, else their birthplace's.
  String? _timezoneFor(UserEntity user) {
    for (final zone in [user.timezone, user.birthTimezone]) {
      if (zone != null && zone.trim().isNotEmpty) return zone;
    }
    return null;
  }
}

typedef _MonthRequest = ({
  DateTime month,
  AstrologyMode mode,
  String languageCode,
  String? timezone,
});
