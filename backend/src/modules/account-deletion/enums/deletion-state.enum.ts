/**
 * Lifecycle of an account through permanent deletion.
 *
 * `ACTIVE -> DELETION_PENDING -> PURGING -> (row deleted)`. There is no path
 * back to ACTIVE: deletion is irreversible by design, enforced by the
 * `users_deletion_state_check` CHECK constraint plus the absence of any
 * transition that writes ACTIVE.
 *
 * This is the AUTHORITATIVE permanence signal — NOT `deletedAt`. The two carry
 * different meanings and both are set on a permanent deletion:
 *
 *   deletedAt set + deletionState ACTIVE  -> legacy soft delete, still
 *                                            restorable by signing in inside
 *                                            the original 30-day window
 *   deletionState <> ACTIVE               -> permanent, no restore, auth fails
 *                                            immediately
 *
 * A permanent deletion sets `deletedAt` too, purely so the existing global
 * softDelete filter hides the account from ordinary application reads while the
 * purge runs. The legacy restore branch must therefore test `deletionState`,
 * never `deletedAt` alone.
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
  PURGING = 'purging',
  RESIDUE_FAILED = 'residue_failed',
  PURGED = 'purged',
  FAILED = 'failed',
}
