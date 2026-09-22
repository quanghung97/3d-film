part of 'journal_list_bloc.dart';

@freezed
sealed class JournalListEvent with _$JournalListEvent {
  /// First load: fetches page 1 of the Chronicle List. The calendar month is
  /// loaded lazily on first switch to [JournalListTab.calendar] rather than
  /// here, so opening the journal never fires two requests at once.
  const factory JournalListEvent.started() = JournalListStarted;

  /// User tapped a segmented tab (`view-selector`, N-1).
  const factory JournalListEvent.tabChanged(JournalListTab tab) =
      JournalListTabChanged;

  /// Pull-to-refresh. Reloads whichever tab is currently active.
  const factory JournalListEvent.refreshed() = JournalListRefreshed;

  /// Near-end scroll on the Chronicle List (`RefreshWrapper.onLoadMore`).
  const factory JournalListEvent.loadMoreRequested() =
      JournalListLoadMoreRequested;

  /// Calendar prev/next chevron. [deltaMonths] is `-1` or `1`.
  const factory JournalListEvent.calendarMonthChanged(int deltaMonths) =
      JournalListCalendarMonthChanged;

  /// A calendar day cell was tapped; loads that day's entries.
  const factory JournalListEvent.calendarDaySelected(DateTime day) =
      JournalListCalendarDaySelected;

  /// The PIN route pushed by an `unlockRequired` re-lock has returned. Clears
  /// the flag and retries only the read that re-locked.
  const factory JournalListEvent.unlockAcknowledged() =
      JournalListUnlockAcknowledged;
}
