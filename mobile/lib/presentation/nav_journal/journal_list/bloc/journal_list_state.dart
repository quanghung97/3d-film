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

    /// True while an idle re-lock (`AUTH-013` / `VAL-001
    /// journal_pin_required`) is pending acknowledgement. Mirrors
    /// [JournalComposeState.unlockRequired]: the screen reacts by pushing
    /// `Routes.journalPin` and clears it via `unlockAcknowledged` on return.
    ///
    /// Deliberately NOT a `status.failure` — a re-lock is recoverable and has
    /// its own exit, whereas a failure renders the error block.
    @Default(false) bool unlockRequired,
  }) = _JournalListState;
}
