/** Journal PIN policy constants (F04, REQ-JOUR-001). */

/** A journal PIN is exactly 6 decimal digits (PRD FR-04.8). */
export const JOURNAL_PIN_REGEX = /^\d{6}$/;

/** Consecutive wrong unlock attempts before the journal is locked. */
export const JOURNAL_PIN_MAX_WRONG_ATTEMPTS = 3;

/** Lock duration after exceeding the wrong-attempt threshold (3 hours). */
export const JOURNAL_PIN_LOCK_DURATION_MS = 3 * 60 * 60 * 1000;

// HIGH-08: a successful unlock()/setPin()/resetPin() grants a sliding idle
// window, not a one-shot "unlocked forever" flag — every journal CRUD call
// re-slides journalPinUnlockedUntil forward by this much (see assertUnlocked()
// in journal.service.ts). 15 minutes of inactivity re-locks the journal.
export const JOURNAL_UNLOCK_IDLE_MS = 15 * 60 * 1000;
