part of 'journal_list_bloc.dart';

/// Which segmented tab (N-1) is active on the journal list screen.
enum JournalListTab {
  /// G-10/G-11 — "Chronicle List".
  chronicle,

  /// G-12/G-13 — "Time Wheel" (calendar).
  calendar,
}

@freezed
abstract class JournalListState with _$JournalListState {
  const factory JournalListState({
    /// First-of-month, normalized to local midnight.
    required DateTime month,

    @Default(JournalListTab.chronicle) JournalListTab tab,

    // -- Chronicle List (offset pagination, D-8) ---------------------------
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    @Default(<JournalEntry>[]) List<JournalEntry> entries,
    @Default(1) int page,
    @Default(false) bool hasNextPage,
    @Default(false) bool isLoadingMore,
    ApiException? error,

    // -- Time Wheel (calendar) ----------------------------------------------
    @Default(AppBlocStatus.initial) AppBlocStatus calendarStatus,
    @Default(<JournalCalendarDay>[]) List<JournalCalendarDay> calendarDays,
    ApiException? calendarError,

    DateTime? selectedDay,
    @Default(AppBlocStatus.initial) AppBlocStatus dayEntriesStatus,
    @Default(<JournalEntry>[]) List<JournalEntry> dayEntries,
    ApiException? dayEntriesError,
  }) = _JournalListState;
}
