part of 'journal_change_pin_bloc.dart';

/// Which of the three PINs the sheet is collecting.
enum JournalChangePinStep { current, newPin, confirm }

/// Why the last attempt did not go through.
enum JournalChangePinError {
  /// The confirmation did not match the new PIN. Local — never sent.
  mismatch,

  /// `VAL-001` / `reason: wrong_current_pin`. Spends one of the three
  /// attempts shared with `unlock`.
  wrongCurrentPin,

  /// `AUTH-004` — three wrong attempts locked the journal for 3 hours.
  locked,

  /// Anything else; [JournalChangePinState.apiError] carries the detail.
  unknown,
}

@immutable
class JournalChangePinState {
  const JournalChangePinState({
    this.probing = true,
    this.statusFailed = false,
    this.needsSetup = false,
    this.step = JournalChangePinStep.current,
    this.pin = '',
    this.currentPin = '',
    this.newPin = '',
    this.submitting = false,
    this.isSuccess = false,
    this.error,
    this.apiError,
    this.lockedUntil,
    this.lockRemaining,
  });

  /// True until the opening probe answers whether the journal is locked.
  ///
  /// Starts true so the keypad never renders first: showing it and then
  /// swapping it for a countdown reads as the screen changing its mind.
  final bool probing;

  /// The opening status request failed; no PIN may be entered until a retry succeeds.
  final bool statusFailed;

  /// The journal has no PIN to change, so the gate must set one instead.
  final bool needsSetup;

  /// The step being collected now.
  final JournalChangePinStep step;

  /// Digits entered so far for [step] — what the indicator renders.
  final String pin;

  /// Completed entries, held until the final submit. Cleared on any refusal.
  final String currentPin;
  final String newPin;

  final bool submitting;
  final bool isSuccess;

  final JournalChangePinError? error;

  /// Detail for [JournalChangePinError.unknown], so the sheet can show the
  /// backend's own localized message rather than generic copy.
  final ApiException? apiError;

  /// Deadline from `AUTH-004`.
  final DateTime? lockedUntil;

  /// Time left on [lockedUntil], ticked locally once a second rather than
  /// re-fetched — the deadline is fixed, so polling for it would be waste.
  final Duration? lockRemaining;

  /// Whether the lockout is still running, and so the whole screen is a
  /// countdown rather than a keypad.
  bool get isLocked => lockedUntil != null;

  JournalChangePinState copyWith({
    bool? probing,
    bool? statusFailed,
    bool? needsSetup,
    JournalChangePinStep? step,
    String? pin,
    String? currentPin,
    String? newPin,
    bool? submitting,
    bool? isSuccess,
    JournalChangePinError? error,
    ApiException? apiError,
    DateTime? lockedUntil,
    Duration? lockRemaining,
    bool clearError = false,
    bool clearLock = false,
  }) => JournalChangePinState(
    probing: probing ?? this.probing,
    statusFailed: statusFailed ?? this.statusFailed,
    needsSetup: needsSetup ?? this.needsSetup,
    step: step ?? this.step,
    pin: pin ?? this.pin,
    currentPin: currentPin ?? this.currentPin,
    newPin: newPin ?? this.newPin,
    submitting: submitting ?? this.submitting,
    isSuccess: isSuccess ?? this.isSuccess,
    error: clearError ? null : (error ?? this.error),
    apiError: clearError ? null : (apiError ?? this.apiError),
    lockedUntil: clearLock ? null : (lockedUntil ?? this.lockedUntil),
    lockRemaining: clearLock ? null : (lockRemaining ?? this.lockRemaining),
  );
}
