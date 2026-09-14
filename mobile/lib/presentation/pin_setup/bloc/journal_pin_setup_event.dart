part of 'journal_pin_setup_bloc.dart';

@immutable
sealed class JournalPinSetupEvent {
  const JournalPinSetupEvent();
}

final class JournalPinDigitPressed extends JournalPinSetupEvent {
  const JournalPinDigitPressed(this.digit);

  final int digit;

  @override
  String toString() => 'JournalPinDigitPressed(**redacted**)';
}

final class JournalPinDeletePressed extends JournalPinSetupEvent {
  const JournalPinDeletePressed();
}

final class JournalPinErrorAnimationCompleted extends JournalPinSetupEvent {
  const JournalPinErrorAnimationCompleted();
}

final class JournalPinSetupStarted extends JournalPinSetupEvent {
  const JournalPinSetupStarted();
}
