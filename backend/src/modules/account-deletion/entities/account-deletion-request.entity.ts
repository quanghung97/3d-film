import { EntitySchema } from '@mikro-orm/core';

import { DeletionRequestState } from '../enums';

/**
 * ACCOUNT_DELETION_REQUEST — durable deletion handle + idempotency record +
 * post-purge tombstone (Task 4/5). Serves three roles over its life, which is
 * why `userId` is nullable and `responseBody` exists — see the database
 * reference, "Idempotency and the tombstone":
 *
 * 1. Live request — `userId` set, `state` in `pending`/`purging`,
 *    `responseBody` holds the exact JSON returned to the client so a retry is
 *    byte-identical.
 * 2. Tombstone — at the end of purge, `userId` is set to NULL and
 *    `responseBody` cleared. What remains is `id`, `idempotencyKeyHash`,
 *    `state = 'purged'`, `completedAt`, `expiresAt`.
 * 3. Expired — swept when `expiresAt` passes.
 *
 * Standalone (does not extend BaseEntity) — no soft-delete/audit columns.
 *
 * No FK on `userId` — see the database reference, "FK policy for the new
 * tables": an `on delete restrict` would make the final `DELETE FROM users`
 * fail at the exact moment the residue check has certified the purge
 * complete.
 */
export class AccountDeletionRequest {
  id!: string;
  userId?: string | null;
  idempotencyKeyHash!: Buffer;
  /**
   * Typed as the enum, not a bare string, so a comparison against a
   * `DeletionRequestState` member is checked rather than silently always-false.
   * The DB column stays `text` with a CHECK constraint (house convention).
   */
  state!: DeletionRequestState;
  requestedAt!: Date;
  /** Null only for legacy irreversible requests; new requests allow recovery until this instant. */
  restoreUntil?: Date | null;
  completedAt?: Date | null;
  expiresAt?: Date | null;
  attempts: number = 0;
  lastError?: string | null;
  residueCheckedAt?: Date | null;
  responseBody?: Record<string, unknown> | null;
}

export const accountDeletionRequestSchema =
  new EntitySchema<AccountDeletionRequest>({
    class: AccountDeletionRequest,
    tableName: 'account_deletion_requests',
    checks: [
      {
        name: 'account_deletion_requests_state_check',
        expression: `"state" in ('pending', 'cancelled', 'purging', 'residue_failed', 'purged', 'failed')`,
      },
    ],
    uniques: [
      {
        name: 'account_deletion_requests_idempotency_key_hash_unique',
        properties: ['idempotencyKeyHash'],
      },
      {
        // Partial so many tombstones (userId = NULL) can coexist — a NULL
        // userId must not collide.
        name: 'account_deletion_requests_user_id_unique',
        properties: ['userId'],
        where: '"user_id" is not null',
      },
    ],
    indexes: [
      {
        name: 'account_deletion_requests_state_index',
        properties: ['state'],
      },
      {
        name: 'account_deletion_requests_state_restore_until_index',
        properties: ['state', 'restoreUntil'],
      },
      {
        name: 'account_deletion_requests_expires_at_index',
        properties: ['expiresAt'],
      },
    ],
    properties: {
      id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
      userId: { type: 'uuid', fieldName: 'user_id', nullable: true },
      idempotencyKeyHash: {
        type: 'Buffer',
        fieldName: 'idempotency_key_hash',
      },
      state: { type: 'text' },
      requestedAt: { type: 'Date', fieldName: 'requested_at' },
      restoreUntil: {
        type: 'Date',
        columnType: 'timestamptz',
        fieldName: 'restore_until',
        nullable: true,
      },
      completedAt: {
        type: 'Date',
        fieldName: 'completed_at',
        nullable: true,
      },
      expiresAt: { type: 'Date', fieldName: 'expires_at', nullable: true },
      attempts: { type: 'integer', default: 0 },
      lastError: { type: 'text', fieldName: 'last_error', nullable: true },
      residueCheckedAt: {
        type: 'Date',
        fieldName: 'residue_checked_at',
        nullable: true,
      },
      responseBody: {
        type: 'jsonb',
        fieldName: 'response_body',
        nullable: true,
      },
    },
  });
