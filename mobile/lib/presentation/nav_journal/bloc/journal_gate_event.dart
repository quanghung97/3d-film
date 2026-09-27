part of 'journal_gate_bloc.dart';

@immutable
sealed class JournalGateEvent {
  const JournalGateEvent();

  /// Re-derives the gate state from scratch: checks the local "PIN has been
  /// set" marker for the signed-in account (never a guarded server call —
  /// see the class doc on [JournalGateBloc] for why). Dispatch again after
  /// any global auth-state mutation (e.g. re-auth) instead of resuming a
  /// cached state.
  const factory JournalGateEvent.started({bool requirePin}) = JournalGateStarted;

  const factory JournalGateEvent.digitEntered(int digit) =
      JournalGatePinDigitEntered;

  const factory JournalGateEvent.deletePressed() = JournalGatePinDeletePressed;

  const factory JournalGateEvent.forgotPinRequested() =
      JournalGateForgotPinRequested;

  const factory JournalGateEvent.reauthRequested(SocialAuthProvider provider) =
      JournalGateReauthRequested;

  const factory JournalGateEvent.successAcknowledged() =
      JournalGateSuccessAcknowledged;
}

final class JournalGateStarted extends JournalGateEvent {
  const JournalGateStarted({this.requirePin = false});

  /// Tab entry requires fresh PIN even if an existing session is unlocked.
  final bool requirePin;
}

final class JournalGatePinDigitEntered extends JournalGateEvent {
  const JournalGatePinDigitEntered(this.digit);

  final int digit;

  @override
  String toString() => 'JournalGatePinDigitEntered(**redacted**)';
}

final class JournalGatePinDeletePressed extends JournalGateEvent {
  const JournalGatePinDeletePressed();
}

final class JournalGateForgotPinRequested extends JournalGateEvent {
  const JournalGateForgotPinRequested();
}

final class JournalGateReauthRequested extends JournalGateEvent {
  const JournalGateReauthRequested(this.provider);

  final SocialAuthProvider provider;
}

final class JournalGateSuccessAcknowledged extends JournalGateEvent {
  const JournalGateSuccessAcknowledged();
}

/// Internal, dispatched by the [JournalGateBloc]'s own countdown timer —
/// never added by UI code.
final class JournalGateLockCountdownTicked extends JournalGateEvent {
  const JournalGateLockCountdownTicked();
}
