/** Journal PIN policy constants (F04, REQ-JOUR-001). */

/** A journal PIN is exactly 6 decimal digits (PRD FR-04.8). */
export const JOURNAL_PIN_REGEX = /^\d{6}$/;

/** Consecutive wrong unlock attempts before the journal is locked. */
export const JOURNAL_PIN_MAX_WRONG_ATTEMPTS = 3;

/** Lock duration after exceeding the wrong-attempt threshold (3 hours). */
export const JOURNAL_PIN_LOCK_DURATION_MS = 3 * 60 * 60 * 1000;

// How fresh a re-authentication must be for resetPin() to accept it as proof.
// The stamp is written by AuthService.social() and consumed one-shot by
// resetPin(); 5 minutes comfortably covers the real client flow (social sign-in
// → identity comparison → session save → reset submit) while keeping the window
// too short to be worth stealing. A user who abandons the flow and returns
// later simply re-authenticates.
export const JOURNAL_REAUTH_WINDOW_MS = 5 * 60 * 1000;

// A PIN grant lasts 60 idle minutes per authenticated session family. Each
// authorized journal request conditionally slides the persisted lease.
export const JOURNAL_UNLOCK_IDLE_MS = 60 * 60 * 1000;
