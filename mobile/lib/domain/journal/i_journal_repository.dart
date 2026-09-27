import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';

import 'entities/journal_calendar_day.dart';
import 'entities/journal_entry.dart';
import 'entities/journal_entry_page.dart';
import 'entities/journal_pin_status.dart';

/// Domain operations currently supported by the Journal data slice (F04).
///
/// The journal is never paywalled (PRIN-003). Every entry operation requires
/// the PIN to have been set and the session unlocked; the backend enforces
/// this server-side and the data layer reports it as an `AppFailure` whose
/// reason is one of the `journal*` values — this contract does not duplicate
/// that state machine client-side.
///
/// Every method throws an `AppFailure` on failure; no transport exception
/// crosses this boundary.
abstract interface class IJournalRepository {
  /// Default number of journal entries requested by a page.
  static const defaultPageSize = 20;

  /// Reads the server-owned journal PIN gate state.
  Future<JournalPinStatus> getPinStatus();

  /// Sets the journal PIN for the first time.
  Future<void> setPin({required String pin, required String confirmPin});

  /// Unlocks the journal session with the PIN. Throws an `AppFailure` whose
  /// reason is `journalLockedOut` after too many wrong attempts, carrying the
  /// lockout deadline.
  Future<void> unlock({required String pin});

  /// Extends the active lease and returns its new server deadline.
  Future<DateTime> keepalive();

  /// Re-locks the current lease and always forgets the local lease.
  Future<void> lock();

  /// Forgets the journal lease without changing the account's auth session.
  void clearLease();

  /// Forgot-PIN recovery: overwrites the PIN after re-authentication.
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  });

  /// Verify the current account with a provider and return a one-use reset proof.
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  });

  /// Changes the PIN, proving knowledge of [currentPin] (UC-JOUR-W-03).
  ///
  /// A wrong [currentPin] throws `VAL-001` with `reason: wrong_current_pin`
  /// and spends one of the three attempts shared with [unlock] before the
  /// journal locks for 3 hours. The unlock session is left as-is: changing a
  /// PIN is not a re-authentication (S-07-01 §4a).
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  });

  /// Lists the authenticated user's journal entries, newest first.
  ///
  /// [day] (`YYYY-MM-DD`) narrows the page to entries created that calendar
  /// day, resolved server-side in the user's timezone.
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = defaultPageSize,
    String? day,
  });

  /// Reads the day markers for one calendar [month] (`YYYY-MM`).
  Future<List<JournalCalendarDay>> getCalendarMonth(String month);

  /// Creates a journal entry. The server always stamps [JournalEntry.entryTimestamp]
  /// with the current time; a backdated client value is rejected.
  Future<JournalEntry> createEntry({required String body, String? title});

  /// Updates an existing entry's body and title.
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  });

  /// Hard-deletes a journal entry. No undo.
  Future<void> deleteEntry(String id);

  /// Sets the AI journal-read opt-in to [enabled] and returns the stored
  /// value (REQ-JOUR-003).
  ///
  /// Idempotent — the desired value is sent rather than a blind flip, so a
  /// retry or a second device cannot land on the opposite of what the user
  /// chose. Requires an unlocked journal: consent ABOUT journal content is
  /// gated behind journal access, so a re-locked session throws `AUTH-013`.
  Future<bool> setAiOptin({required bool enabled});
}
