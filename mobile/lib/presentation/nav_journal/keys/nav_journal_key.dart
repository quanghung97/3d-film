import 'package:flutter/foundation.dart';

/// Widget test keys for the `nav_journal` feature (Flow G). One key utility
/// per feature — see `.agents/rules/testing.md`. Extended as later PRs add
/// list/calendar/compose/detail screens; PR4 populates the PIN-gate keys.
abstract final class NavJournalKey {
  // -- gate / PIN (G-01..G-06) ----------------------------------------------
  static const pinScreen = ValueKey<String>('journal.pinScreen');
  static const pinBackButton = ValueKey<String>('journal.pinBackButton');
  static const pinIndicator = ValueKey<String>('journal.pinIndicator');
  static const pinKeypad = ValueKey<String>('journal.pinKeypad');

  /// Blocking overlay drawn over the in-tab popup while the status probe or a
  /// submission is in flight. The keypad stays mounted underneath it.
  static const pinGateLoading = ValueKey<String>('journal.pinGateLoading');

  static ValueKey<String> pinDigit(int d) =>
      ValueKey<String>('journal.pinDigit.$d');

  static const pinDelete = ValueKey<String>('journal.pinDelete');
  static const forgotPinButton = ValueKey<String>('journal.forgotPinButton');

  /// R-01 "N attempts left" countdown under the PIN dots.
  static const pinAttemptsLeft = ValueKey<String>('journal.pinAttemptsLeft');
  static const lockedCountdown = ValueKey<String>('journal.lockedCountdown');
  static const lockedBackHome = ValueKey<String>('journal.lockedBackHome');
  static const reauthGoogleButton = ValueKey<String>(
    'journal.reauthGoogleButton',
  );
  static const reauthAppleButton = ValueKey<String>(
    'journal.reauthAppleButton',
  );
  static const reauthFacebookButton = ValueKey<String>(
    'journal.reauthFacebookButton',
  );
  static const signInToResetButton = ValueKey<String>(
    'journal.signInToResetButton',
  );
  static const reauthError = ValueKey<String>('journal.reauthError');
  static const successModal = ValueKey<String>('journal.successModal');
  static const successCta = ValueKey<String>('journal.successCta');

  // -- in-tab shell (PR7) -----------------------------------------------------
  /// Shown in-tab while [JournalGateBloc] resolves or before the pushed
  /// `Routes.journalPin` route returns.
  static const shellLoading = ValueKey<String>('journal.shellLoading');

  /// Shown on the tab when the PIN popup was dismissed without unlocking:
  /// blurred placeholder content behind a message and a way back in.
  static const lockedPrompt = ValueKey<String>('journal.lockedPrompt');
  static const lockedPromptCta = ValueKey<String>('journal.lockedPromptCta');

  // -- list / calendar (G-10..G-13) -----------------------------------------
  static const listScreen = ValueKey<String>('journal.listScreen');
  static const listScrollable = ValueKey<String>('journal.listScrollable');
  static const tabChronicle = ValueKey<String>('journal.tabChronicle');
  static const tabTimeWheel = ValueKey<String>('journal.tabTimeWheel');
  static const emptyState = ValueKey<String>('journal.emptyState');
  static const emptyCta = ValueKey<String>('journal.emptyCta');

  static ValueKey<String> entryCard(String id) =>
      ValueKey<String>('journal.entryCard.$id');

  static const calendarMonth = ValueKey<String>('journal.calendarMonth');
  static const calendarPrevMonth = ValueKey<String>(
    'journal.calendarPrevMonth',
  );
  static const calendarNextMonth = ValueKey<String>(
    'journal.calendarNextMonth',
  );

  static ValueKey<String> calendarDay(DateTime d) =>
      ValueKey<String>('journal.calendarDay.${d.toIso8601String()}');

  /// Label naming the selected day above its entry cards.
  static const calendarDayLabel = ValueKey<String>('journal.calendarDayLabel');

  static const calendarDayEntriesEmpty = ValueKey<String>(
    'journal.calendarDayEntriesEmpty',
  );

  /// Recoverable-error blocks. A re-lock routes to the PIN screen instead and
  /// never renders these.
  static const listError = ValueKey<String>('journal.listError');
  static const listRetryButton = ValueKey<String>('journal.listRetryButton');
  static const calendarError = ValueKey<String>('journal.calendarError');
  static const calendarRetryButton = ValueKey<String>(
    'journal.calendarRetryButton',
  );

  // -- compose write/edit (G-14..G-16) --------------------------------------
  static const composeScreen = ValueKey<String>('journal.composeScreen');
  static const composeBackButton = ValueKey<String>(
    'journal.composeBackButton',
  );
  static const composeTitleField = ValueKey<String>(
    'journal.composeTitleField',
  );
  static const composeBodyField = ValueKey<String>('journal.composeBodyField');
  static const composeSaveButton = ValueKey<String>(
    'journal.composeSaveButton',
  );
  static const composeTimestamp = ValueKey<String>('journal.composeTimestamp');

  // -- detail (G-17) ---------------------------------------------------------
  static const detailScreen = ValueKey<String>('journal.detailScreen');
  static const detailBackButton = ValueKey<String>('journal.detailBackButton');
  static const detailMoreButton = ValueKey<String>('journal.detailMoreButton');
  static const detailTitle = ValueKey<String>('journal.detailTitle');
  static const detailBody = ValueKey<String>('journal.detailBody');
  static const detailTimestamp = ValueKey<String>('journal.detailTimestamp');
  static const detailEditButton = ValueKey<String>('journal.detailEditButton');

  /// Delete item inside the overflow menu the "more" button opens. Deleting
  /// is a two-step gesture — menu, then the G-20 confirm modal.
  static const detailDeleteMenuItem = ValueKey<String>(
    'journal.detailDeleteMenuItem',
  );

  // -- modals (G-20 delete-confirm, G-21 save-confirm, G-22 cancel) --------
  static const deleteConfirmModal = ValueKey<String>(
    'journal.deleteConfirmModal',
  );
  static const deleteConfirmCancelCta = ValueKey<String>(
    'journal.deleteConfirmCancelCta',
  );
  static const deleteConfirmCta = ValueKey<String>('journal.deleteConfirmCta');
  static const saveConfirmModal = ValueKey<String>('journal.saveConfirmModal');
  static const saveConfirmSaveCta = ValueKey<String>(
    'journal.saveConfirmSaveCta',
  );
  static const saveConfirmDiscardCta = ValueKey<String>(
    'journal.saveConfirmDiscardCta',
  );
  static const cancelModal = ValueKey<String>('journal.cancelModal');
  static const cancelKeepWritingCta = ValueKey<String>(
    'journal.cancelKeepWritingCta',
  );
  static const cancelDiscardCta = ValueKey<String>('journal.cancelDiscardCta');
}
