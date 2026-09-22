import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';

/// Whether an [ApiException] means "the journal needs the PIN screen" rather
/// than "the request failed".
///
/// Two distinct backend conditions land here, and both resolve the same way —
/// send the user to `Routes.journalPin`:
/// - `AUTH-013` — a PIN exists but the 15-minute sliding unlock window lapsed
///   (`journal.service.ts` `assertUnlocked()`). Deliberately not `AUTH-001`,
///   which would force-logout the whole app for an ordinary re-lock.
/// - `VAL-001` with `reason: journal_pin_required` — no PIN hash at all yet.
///
/// Lives in `domain/` because more than one bloc asks the question: compose
/// (mid-write re-lock) and list/calendar (idle re-lock). Two private copies
/// would be free to drift, and the cost of drift is a dead-end screen — the
/// exact bug this consolidation fixes.
extension JournalUnlockFailure on ApiException {
  bool get requiresJournalUnlock {
    if (code == AppErrorCodeConstants.journalUnlockRequired) return true;
    return code == AppErrorCodeConstants.validationFailed &&
        meta['reason'] == 'journal_pin_required';
  }
}
