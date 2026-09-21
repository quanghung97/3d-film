part of 'journal_gate_bloc.dart';

@immutable
sealed class JournalGateState {
  const JournalGateState();
}

/// Transient: resolving whether the signed-in account has ever set a
/// journal PIN.
final class JournalGateChecking extends JournalGateState {
  const JournalGateChecking();
}

/// G-01 — no PIN set yet (or set on a device this install has no local
/// memory of; see [JournalGateBloc] class doc). [isReset] means this is the
/// forgot-PIN path re-entering a PIN after re-auth, so the digits are
/// submitted to `resetPin` rather than `setPin`.
final class JournalGateNeedSetPin extends JournalGateState {
  const JournalGateNeedSetPin({
    this.pin = '',
    this.isReset = false,
    this.error,
    this.submitting = false,
  });

  final String pin;
  final bool isReset;
  final String? error;
  final bool submitting;
}

/// G-02 — re-entering the PIN to confirm the first entry from
/// [JournalGateNeedSetPin].
final class JournalGateConfirmPin extends JournalGateState {
  const JournalGateConfirmPin({
    required this.firstPin,
    this.pin = '',
    this.isReset = false,
    this.error,
    this.submitting = false,
  });

  final String firstPin;
  final String pin;
  final bool isReset;
  final String? error;
  final bool submitting;
}

/// G-03 — PIN just created/reset; the screen shows the ornamental success
/// modal, then [JournalGateSuccessAcknowledged] moves to [JournalGateUnlocked].
final class JournalGateSuccess extends JournalGateState {
  const JournalGateSuccess();
}

/// G-04 — PIN is set; unlocking the session.
final class JournalGateNeedUnlock extends JournalGateState {
  const JournalGateNeedUnlock({
    this.pin = '',
    this.error,
    this.submitting = false,
  });

  final String pin;
  final String? error;
  final bool submitting;
}

/// G-05 — locked after too many wrong attempts (AUTH-004). [remaining] is
/// recomputed by a local 1s timer from [lockedUntil]; the bloc never
/// re-calls the API to learn the deadline (it only ever has the one the
/// 423 response carried).
final class JournalGateLocked extends JournalGateState {
  const JournalGateLocked({required this.lockedUntil, required this.remaining});

  final DateTime lockedUntil;
  final Duration remaining;
}

/// G-06 — forgot-PIN re-authentication in flight.
final class JournalGateReauth extends JournalGateState {
  const JournalGateReauth({this.error, this.submitting = false});

  final String? error;
  final bool submitting;
}

/// Session unlocked; the journal content (list/compose/detail, later PRs)
/// may render.
final class JournalGateUnlocked extends JournalGateState {
  const JournalGateUnlocked();
}
