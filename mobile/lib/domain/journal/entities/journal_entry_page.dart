import 'package:freezed_annotation/freezed_annotation.dart';

import 'journal_entry.dart';

part 'journal_entry_page.freezed.dart';

/// Offset-paginated page returned by the journal entry list operation.
@freezed
abstract class JournalEntryPage with _$JournalEntryPage {
  /// Creates an entry page and its offset pagination metadata.
  const factory JournalEntryPage({
    /// Entries in server response order (newest first).
    required List<JournalEntry> entries,

    /// 1-based page number requested.
    required int page,

    /// Maximum number of entries requested per page.
    required int limit,

    /// Total matching entry count, when the backend computes it.
    required int? total,

    /// Total page count, when the backend computes it.
    required int? totalPages,

    /// Whether a later page exists.
    required bool hasNextPage,

    /// Whether an earlier page exists.
    required bool hasPrevPage,
  }) = _JournalEntryPage;
}
