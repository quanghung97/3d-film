import 'package:freezed_annotation/freezed_annotation.dart';

part 'journal_entry.freezed.dart';

/// One journal entry (F04 — REQ-JOUR-01..04).
@freezed
abstract class JournalEntry with _$JournalEntry {
  /// Creates a validated displayable journal entry value.
  const factory JournalEntry({
    /// Stable entry identifier.
    required String id,

    /// Id of the CalendarDay row this entry belongs to; server-resolved from
    /// the entry's creation timestamp and the user's timezone.
    required String calendarDayId,

    /// Journal body text (decrypted server-side on read).
    required String body,

    /// Optional entry title; null for an entry saved without one.
    required String? title,

    /// Server-owned creation moment. Entries can never be backdated.
    required DateTime entryTimestamp,

    /// Row creation timestamp.
    required DateTime createdAt,

    /// Row last-update timestamp.
    required DateTime updatedAt,
  }) = _JournalEntry;
}
