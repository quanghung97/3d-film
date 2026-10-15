import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/domain/journal/i_journal_repository.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/shared/extensions/num_extensions.dart';

part 'journal_list_bloc.freezed.dart';
part 'journal_list_event.dart';
part 'journal_list_state.dart';

/// Drives the Calendar tab's Journal sub-tab: every entry (offset-paginated),
/// the shown month's journal markers, and the picked day's entries.
@injectable
class JournalListBloc extends Bloc<JournalListEvent, JournalListState> {
  JournalListBloc(this._repository)
    : super(JournalListState(month: _monthOnly(DateTime.now()))) {
    on<JournalListStarted>(_onStarted);
    on<JournalListRefreshed>(_onRefreshed);
    on<JournalListLoadMoreRequested>(_onLoadMoreRequested);
    on<JournalListCalendarMonthShown>(_onCalendarMonthShown);
    on<JournalListCalendarDaySelected>(_onCalendarDaySelected);
    on<JournalListCalendarDayCleared>(_onCalendarDayCleared);
    on<JournalListUnlockAcknowledged>(_onUnlockAcknowledged);
    on<JournalListVisitAccessChanged>(_onVisitAccessChanged);
  }

  final IJournalRepository _repository;

  int? _visit;
  bool _canRead = true;
  var _accessVersion = 0;

  /// Home revokes reads synchronously before clearing the lease. Cached content
  /// survives concealment, but work from the abandoned visit cannot land.
  void setVisitAccess({
    required int visit,
    required bool authorized,
    required DateTime month,
    DateTime? selectedDay,
    bool refresh = true,
  }) {
    if (_visit == visit && _canRead == authorized) return;
    _visit = visit;
    _canRead = authorized;
    _accessVersion++;
    _listVersion++;
    _calendarVersion++;
    _dayVersion++;
    _relockedSurface = null;
    add(
      JournalListEvent.visitAccessChanged(
        accessVersion: _accessVersion,
        month: month,
        selectedDay: selectedDay,
        refresh:
            authorized &&
            (refresh ||
                state.status.isInitial ||
                state.status.isLoading ||
                state.calendarStatus.isInitial ||
                state.calendarStatus.isLoading ||
                (selectedDay != null &&
                    (state.dayEntriesStatus.isInitial ||
                        state.dayEntriesStatus.isLoading))),
      ),
    );
  }

  Future<void> _onVisitAccessChanged(
    JournalListVisitAccessChanged event,
    Emitter<JournalListState> emit,
  ) async {
    if (event.accessVersion != _accessVersion) return;
    final month = _monthOnly(event.month);
    final monthChanged = state.month != month;
    final dayChanged = state.selectedDay != event.selectedDay;
    emit(
      state.copyWith(
        month: month,
        selectedDay: event.selectedDay,
        status: state.status.isLoading ? AppBlocStatus.initial : state.status,
        calendarDays: monthChanged ? const [] : state.calendarDays,
        calendarStatus: monthChanged || state.calendarStatus.isLoading
            ? AppBlocStatus.initial
            : state.calendarStatus,
        calendarError: monthChanged ? null : state.calendarError,
        dayEntries: dayChanged ? const [] : state.dayEntries,
        dayEntriesStatus: dayChanged || state.dayEntriesStatus.isLoading
            ? AppBlocStatus.initial
            : state.dayEntriesStatus,
        dayEntriesError: dayChanged ? null : state.dayEntriesError,
        isLoadingMore: false,
        unlockRequired: false,
      ),
    );
    if (event.refresh) {
      await _onRefreshed(
        JournalListRefreshed(accessVersion: event.accessVersion),
        emit,
      );
    }
  }

  var _listVersion = 0;
  var _calendarVersion = 0;
  var _dayVersion = 0;

  /// Which read hit the re-lock, so `unlockAcknowledged` retries that one
  /// rather than reloading all three — a blind reload would fire requests the
  /// user never asked for, including a calendar month never opened.
  _RelockedSurface? _relockedSurface;

  static DateTime _monthOnly(DateTime value) =>
      DateTime(value.year, value.month);

  Future<void> _onStarted(
    JournalListStarted event,
    Emitter<JournalListState> emit,
  ) async {
    await _loadFirstPage(emit);
  }

  Future<void> _onRefreshed(
    JournalListRefreshed event,
    Emitter<JournalListState> emit,
  ) async {
    if (!_canRead ||
        (event.accessVersion != null &&
            event.accessVersion != _accessVersion)) {
      return;
    }
    final accessVersion = _accessVersion;
    await _loadFirstPage(emit);
    if (!_canRead ||
        accessVersion != _accessVersion ||
        emit.isDone ||
        state.unlockRequired) {
      return;
    }
    if (_visit != null || !state.calendarStatus.isInitial) {
      await _loadCalendarMonth(emit, state.month);
    }
    if (!_canRead ||
        accessVersion != _accessVersion ||
        emit.isDone ||
        state.unlockRequired) {
      return;
    }
    final selectedDay = state.selectedDay;
    if (selectedDay != null) {
      await _loadDayEntries(emit, selectedDay);
    }
  }

  Future<void> _onLoadMoreRequested(
    JournalListLoadMoreRequested event,
    Emitter<JournalListState> emit,
  ) async {
    if (!_canRead ||
        state.status.isLoading ||
        state.isLoadingMore ||
        !state.hasNextPage) {
      return;
    }

    final requestVersion = ++_listVersion;
    final nextPage = state.page + 1;
    emit(state.copyWith(isLoadingMore: true, error: null));

    try {
      final result = await _repository.getEntries(page: nextPage);
      if (emit.isDone || requestVersion != _listVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          entries: [...state.entries, ...result.entries],
          page: result.page,
          hasNextPage: result.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _listVersion) return;
      if (error.requiresJournalUnlock) {
        _relockedSurface = _RelockedSurface.list;
        emit(state.copyWith(isLoadingMore: false, unlockRequired: true));
        return;
      }
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }

  Future<void> _onCalendarMonthShown(
    JournalListCalendarMonthShown event,
    Emitter<JournalListState> emit,
  ) async {
    if (!_canRead) return;
    final newMonth = _monthOnly(event.month);
    if (newMonth == state.month &&
        (state.calendarStatus.isSuccess || state.calendarStatus.isLoading)) {
      return;
    }
    emit(
      state.copyWith(
        month: newMonth,
        selectedDay: null,
        dayEntries: const [],
        dayEntriesStatus: AppBlocStatus.initial,
      ),
    );
    await _loadCalendarMonth(emit, newMonth);
  }

  Future<void> _onCalendarDaySelected(
    JournalListCalendarDaySelected event,
    Emitter<JournalListState> emit,
  ) async {
    if (!_canRead) return;
    final day = DateTime(event.day.year, event.day.month, event.day.day);
    emit(state.copyWith(selectedDay: day));
    await _loadDayEntries(emit, day);
  }

  Future<void> _onCalendarDayCleared(
    JournalListCalendarDayCleared event,
    Emitter<JournalListState> emit,
  ) async {
    // Invalidates a day read still in flight, so it cannot land afterwards.
    _dayVersion++;
    emit(
      state.copyWith(
        selectedDay: null,
        dayEntries: const [],
        dayEntriesStatus: AppBlocStatus.initial,
        dayEntriesError: null,
      ),
    );
  }

  Future<void> _loadFirstPage(Emitter<JournalListState> emit) async {
    if (!_canRead || state.status.isLoading) return;

    final requestVersion = ++_listVersion;
    emit(state.copyWith(status: AppBlocStatus.loading, error: null));

    try {
      final result = await _repository.getEntries();
      if (emit.isDone || requestVersion != _listVersion) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.success,
          entries: result.entries,
          page: result.page,
          hasNextPage: result.hasNextPage,
          isLoadingMore: false,
          error: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _listVersion) return;
      if (error.requiresJournalUnlock) {
        _relockedSurface = _RelockedSurface.list;
        emit(
          state.copyWith(
            status: AppBlocStatus.initial,
            isLoadingMore: false,
            unlockRequired: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          isLoadingMore: false,
          error: error,
        ),
      );
    }
  }

  Future<void> _loadCalendarMonth(
    Emitter<JournalListState> emit,
    DateTime month,
  ) async {
    if (!_canRead) return;
    final requestVersion = ++_calendarVersion;
    emit(state.copyWith(calendarStatus: AppBlocStatus.loading));

    try {
      final days = await _repository.getCalendarMonth(
        '${month.year.toString().padLeft(4, '0')}-${month.month.toTwoDigits}',
      );
      if (emit.isDone || requestVersion != _calendarVersion) return;
      emit(
        state.copyWith(
          calendarStatus: AppBlocStatus.success,
          calendarDays: days,
          calendarError: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _calendarVersion) return;
      if (error.requiresJournalUnlock) {
        _relockedSurface = _RelockedSurface.calendar;
        emit(
          state.copyWith(
            calendarStatus: AppBlocStatus.initial,
            unlockRequired: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          calendarStatus: AppBlocStatus.failure,
          calendarError: error,
        ),
      );
    }
  }

  Future<void> _loadDayEntries(
    Emitter<JournalListState> emit,
    DateTime day,
  ) async {
    if (!_canRead) return;
    final requestVersion = ++_dayVersion;
    emit(state.copyWith(dayEntriesStatus: AppBlocStatus.loading));

    try {
      final result = await _repository.getEntries(day: day.toYYYYMMDD());
      if (emit.isDone || requestVersion != _dayVersion) return;
      emit(
        state.copyWith(
          dayEntriesStatus: AppBlocStatus.success,
          dayEntries: result.entries,
          dayEntriesError: null,
        ),
      );
    } on AppFailure catch (error) {
      if (emit.isDone || requestVersion != _dayVersion) return;
      if (error.requiresJournalUnlock) {
        _relockedSurface = _RelockedSurface.dayEntries;
        emit(
          state.copyWith(
            dayEntriesStatus: AppBlocStatus.initial,
            unlockRequired: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          dayEntriesStatus: AppBlocStatus.failure,
          dayEntriesError: error,
        ),
      );
    }
  }

  Future<void> _onUnlockAcknowledged(
    JournalListUnlockAcknowledged event,
    Emitter<JournalListState> emit,
  ) async {
    final surface = _relockedSurface;
    _relockedSurface = null;
    emit(state.copyWith(unlockRequired: false));

    switch (surface) {
      case _RelockedSurface.list:
        await _loadFirstPage(emit);
      case _RelockedSurface.calendar:
        await _loadCalendarMonth(emit, state.month);
      case _RelockedSurface.dayEntries:
        final day = state.selectedDay;
        if (day != null) await _loadDayEntries(emit, day);
      case null:
        return;
    }
  }
}

/// Which read raised [JournalListState.unlockRequired].
enum _RelockedSurface { list, calendar, dayEntries }
