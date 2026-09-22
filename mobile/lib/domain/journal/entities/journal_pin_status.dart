/// Current server-owned state of the journal PIN gate.
class JournalPinStatus {
  const JournalPinStatus({
    required this.set,
    required this.unlocked,
    this.lockedUntil,
  });

  /// Whether the account has a journal PIN configured.
  final bool set;

  /// Whether the current journal unlock window is still active.
  final bool unlocked;

  /// Lockout deadline, or `null` when the journal is not locked out.
  final DateTime? lockedUntil;
}
