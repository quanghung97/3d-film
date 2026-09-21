import 'package:flutter/foundation.dart';

/// Widget test keys for the `nav_journal` feature (Flow G). One key utility
/// per feature — see `.agents/rules/testing.md`. Extended as later PRs add
/// list/calendar/compose/detail screens; PR4 populates the PIN-gate keys.
abstract final class NavJournalKey {
  // -- gate / PIN (G-01..G-06) ----------------------------------------------
  static const pinScreen = ValueKey<String>('journal.pinScreen');
  static const pinIndicator = ValueKey<String>('journal.pinIndicator');
  static const pinKeypad = ValueKey<String>('journal.pinKeypad');

  static ValueKey<String> pinDigit(int d) =>
      ValueKey<String>('journal.pinDigit.$d');

  static const pinDelete = ValueKey<String>('journal.pinDelete');
  static const forgotPinButton = ValueKey<String>('journal.forgotPinButton');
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
  static const reauthError = ValueKey<String>('journal.reauthError');
  static const successModal = ValueKey<String>('journal.successModal');
  static const successCta = ValueKey<String>('journal.successCta');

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
}
