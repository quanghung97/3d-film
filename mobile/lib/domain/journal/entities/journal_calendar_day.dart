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

    /// Whether a life event falls on [day] (UC-JOUR-S-02 — journal and events
    /// share one axis).
    ///
    /// NOT RENDERED YET, on purpose. Two things are missing and neither is
    /// this layer's to invent:
    ///  - no marker design exists (Figma `341:10344` draws only the journal
    ///    star), so there is nothing to draw;
    ///  - the backend never writes `calendar_days.has_event`, so it is always
    ///    `false` today.
    /// Parsed now so the contract is honoured and the day cell can render it
    /// the moment either gap closes.
    @Default(false) bool hasEvent,
  }) = _JournalCalendarDay;
}
