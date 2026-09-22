/// Analytics event and parameter names, in one place.
///
/// Firebase silently drops events whose names do not match `[a-z_][a-z0-9_]*`
/// and truncates past 40 characters, so a typo here becomes missing data
/// rather than an error. Naming them once means the constant is what tests
/// assert against, not a string retyped at each call site.
///
/// **Never** attach journal content, a PIN, or anything derived from one.
/// `entry_id` is a uuid and carries nothing about what was written.
abstract final class AnalyticsEvents {
  /// A journal PIN was created for the first time. KPI Activation
  /// (`10-event-tracking.md`).
  static const journalPinSet = 'journal_pin_set';

  /// An unlock attempt resolved, successfully or not.
  /// Params: [paramSuccess], [paramFailCount].
  static const journalUnlock = 'journal_unlock';

  /// Three wrong attempts locked the journal for 3 hours.
  static const journalLocked3h = 'journal_locked_3h';

  /// A new entry was saved. Param: [paramEntryId].
  static const journalEntryCreate = 'journal_entry_create';

  /// An existing entry was saved. Param: [paramEntryId].
  static const journalEntryUpdate = 'journal_entry_update';

  /// An entry was hard-deleted. Param: [paramEntryId].
  static const journalEntryDelete = 'journal_entry_delete';

  /// The AI journal-read consent changed. Param: [paramOptIn].
  static const aiJournalOptInChange = 'ai_journal_opt_in_change';

  // ── Parameters ───────────────────────────────────────────────────────────

  /// Encodes a flag for the wire.
  ///
  /// Firebase accepts only `String` and `num` parameters and enforces it with
  /// a runtime assertion — passing a `bool` throws inside `logEvent`, and
  /// because analytics failures are deliberately swallowed the event is simply
  /// never recorded. Going through here keeps that mistake impossible.
  static String flag({required bool value}) => value ? 'true' : 'false';

  static const paramSuccess = 'success';

  /// How many wrong attempts preceded this one, derived from the backend's
  /// `attemptsLeft` — the counter is server-side, so a client-local tally
  /// would reset on restart and under-report.
  static const paramFailCount = 'fail_count';

  /// Entry uuid. Identifies the row, never its contents.
  static const paramEntryId = 'entry_id';

  static const paramOptIn = 'opt_in';
}
