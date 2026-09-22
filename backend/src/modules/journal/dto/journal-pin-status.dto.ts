/**
 * Current journal PIN state for the authenticated account.
 *
 * This endpoint reports gate state without requiring an unlocked journal
 * session, so the client can choose the correct screen before it reads any
 * journal content.
 */
export class JournalPinStatusDto {
  /** Whether the account has a journal PIN hash. */
  set!: boolean;

  /** Whether the current sliding journal unlock window is still active. */
  unlocked!: boolean;

  /** Lockout deadline in ISO-8601 form, or `null` when not locked. */
  lockedUntil!: string | null;
}
