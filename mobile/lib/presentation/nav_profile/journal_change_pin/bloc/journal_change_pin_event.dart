part of 'journal_change_pin_bloc.dart';

@immutable
sealed class JournalChangePinEvent {
  const JournalChangePinEvent();

  const factory JournalChangePinEvent.started() = JournalChangePinStarted;

  const factory JournalChangePinEvent.digitEntered(int digit) =
      JournalChangePinDigitEntered;

  const factory JournalChangePinEvent.deletePressed() =
      JournalChangePinDeletePressed;

  const factory JournalChangePinEvent.lockCountdownTicked() =
      JournalChangePinLockCountdownTicked;
}

/// Probes the journal session as the screen opens.
///
/// A journal locked by too many wrong guesses refuses `changePin` outright
/// (`AUTH-004`), so without this the user would type all three PINs before
/// being told the lockout is still running.
final class JournalChangePinStarted extends JournalChangePinEvent {
  const JournalChangePinStarted();
}

/// One keypad digit for the step currently in progress.
final class JournalChangePinDigitEntered extends JournalChangePinEvent {
  const JournalChangePinDigitEntered(this.digit);

  final int digit;
}

/// One second of the lockout elapsed — see [JournalChangePinStarted].
final class JournalChangePinLockCountdownTicked extends JournalChangePinEvent {
  const JournalChangePinLockCountdownTicked();
}

/// Backspace on the step currently in progress.
final class JournalChangePinDeletePressed extends JournalChangePinEvent {
  const JournalChangePinDeletePressed();
}
