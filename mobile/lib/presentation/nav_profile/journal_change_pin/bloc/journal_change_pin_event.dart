part of 'journal_change_pin_bloc.dart';

@immutable
sealed class JournalChangePinEvent {
  const JournalChangePinEvent();

  const factory JournalChangePinEvent.digitEntered(int digit) =
      JournalChangePinDigitEntered;

  const factory JournalChangePinEvent.deletePressed() =
      JournalChangePinDeletePressed;
}

/// One keypad digit for the step currently in progress.
final class JournalChangePinDigitEntered extends JournalChangePinEvent {
  const JournalChangePinDigitEntered(this.digit);

  final int digit;
}

/// Backspace on the step currently in progress.
final class JournalChangePinDeletePressed extends JournalChangePinEvent {
  const JournalChangePinDeletePressed();
}
