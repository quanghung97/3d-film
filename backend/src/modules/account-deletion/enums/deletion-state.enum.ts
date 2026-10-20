/**
 * ACTIVE -> DELETION_PENDING -> PURGING -> (row deleted).
 * A pending request with a future restoreUntil may return to ACTIVE only
 * after verified social sign-in and explicit reactivation consent.
 * Legacy requests without a deadline and final purge states remain irreversible.
 * deletedAt also hides deactivated accounts from ordinary application reads.
 */
export enum AccountDeletionState {
  ACTIVE = 'active',
  DELETION_PENDING = 'deletion_pending',
  PURGING = 'purging',
}

/**
 * State of a single `account_deletion_requests` row.
 *
 * `RESIDUE_FAILED` is terminal-but-unfinished: the purge ran, the residue check
 * found attributable data still present, and the `users` row was deliberately
 * NOT deleted. The account stays inaccessible and an operator must intervene —
 * it must never revert to active.
 */
export enum DeletionRequestState {
  PENDING = 'pending',
  CANCELLED = 'cancelled',
  PURGING = 'purging',
  RESIDUE_FAILED = 'residue_failed',
  PURGED = 'purged',
  FAILED = 'failed',
}
