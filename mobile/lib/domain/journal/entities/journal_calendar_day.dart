import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_calendar_day.freezed.dart';

/// One day marker in the journal calendar month view (G-13).
@freezed
abstract class JournalCalendarDay with _$JournalCalendarDay {
  /// Creates a validated calendar day marker value.
  const factory JournalCalendarDay({
    /// Date-only, `YYYY-MM-DD`, resolved server-side in the user's timezone.
    required String day,

    /// Whether at least one journal entry exists for [day].
    required bool hasJournal,
  }) = _JournalCalendarDay;
}
