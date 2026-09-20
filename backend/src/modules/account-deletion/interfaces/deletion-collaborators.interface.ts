import type { EntityManager } from '@mikro-orm/postgresql';

/**
 * Collaborator ports for the deletion lifecycle.
 *
 * These are interfaces + injection tokens rather than direct imports of the
 * concrete services on purpose: the auth, quota, outbox and payment modules all
 * need to participate in a deletion, and importing their services here would
 * create an import cycle (auth already depends on users, payment already
 * depends on users). The account-deletion module owns the CONTRACT; each module
 * binds its own implementation.
 */

export const SESSION_REVOKER = 'SESSION_REVOKER';
export const QUOTA_IDENTITY = 'QUOTA_IDENTITY';
export const OUTBOX = 'OUTBOX';
export const LINEAGE_DETACHER = 'LINEAGE_DETACHER';

/** The @SqsJob wire type the purge worker registers under. */
export const ACCOUNT_PURGE_JOB_TYPE = 'account-purge';

export interface SessionRevoker {
  /** Revoke every live session for the user. Returns how many were revoked. */
  revokeAllForUser(userId: string, tx?: EntityManager): Promise<number>;
}

export interface QuotaIdentityResolver {
  /**
   * Resolve and persist the user's opaque quota subject. MUST be called before
   * anything mutates `user_oauth_identities` — the provider subject is the only
   * input to the alias, and the purge destroys it.
   */
  resolveForUser(tx: EntityManager, userId: string): Promise<string>;

  /**
   * Give the subject a finite `purge_after`, called only once the account has
   * left ACTIVE. An active account's subject must never expire.
   */
  scheduleExpiry(tx: EntityManager, userId: string, now: Date): Promise<void>;
}

export interface OutboxWriter {
  enqueue(
    tx: EntityManager,
    type: string,
    payload: Record<string, unknown>,
  ): void;
}

export interface LineageDetacher {
  /**
   * Null the application owner on any subscription lineage this user owns, at
   * deletion-accept time rather than at final purge, so store webhooks arriving
   * during the purge do not treat a deleting account as the current owner. The
   * entitlement survives and remains re-claimable.
   */
  detachOwner(tx: EntityManager, userId: string): Promise<void>;
}
