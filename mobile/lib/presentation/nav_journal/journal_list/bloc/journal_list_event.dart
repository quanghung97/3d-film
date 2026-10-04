part of 'journal_list_bloc.dart';

@freezed
sealed class JournalListEvent with _$JournalListEvent {
  /// First load: fetches page 1 of the journal's entries.
  const factory JournalListEvent.started() = JournalListStarted;

  /// Reloads the entries, plus the shown month and picked day if any.
  const factory JournalListEvent.refreshed() = JournalListRefreshed;

  /// Near-end scroll on the Chronicle List (`RefreshWrapper.onLoadMore`).
  const factory JournalListEvent.loadMoreRequested() =
      JournalListLoadMoreRequested;

  /// The Calendar tab shows [month]: loads its journal markers, unless that
  /// month is already loaded, and drops a picked day from another month.
  const factory JournalListEvent.calendarMonthShown(DateTime month) =
      JournalListCalendarMonthShown;

  /// A calendar day was picked; loads that day's entries.
  const factory JournalListEvent.calendarDaySelected(DateTime day) =
      JournalListCalendarDaySelected;

  /// The picked day was tapped again; the list returns to every entry.
  const factory JournalListEvent.calendarDayCleared() =
      JournalListCalendarDayCleared;

  /// The PIN route pushed by an `unlockRequired` re-lock has returned. Clears
  /// the flag and retries only the read that re-locked.
  const factory JournalListEvent.unlockAcknowledged() =
      JournalListUnlockAcknowledged;
}
