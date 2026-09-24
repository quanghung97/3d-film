/// Current server-owned state of the journal PIN gate.
class JournalPinStatus {
  const JournalPinStatus({
    required this.set,
    required this.unlocked,
    this.lockedUntil,
    this.unlockedUntil,
  });

  /// Whether the account has a journal PIN configured.
  final bool set;

  /// Whether the current journal unlock window is still active.
  final bool unlocked;

  /// Lockout deadline, or `null` when the journal is not locked out.
  final DateTime? lockedUntil;

  /// Server deadline for the active sliding unlock lease, or null when locked.
  final DateTime? unlockedUntil;
}
