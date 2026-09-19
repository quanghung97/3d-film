import { EntitySchema } from '@mikro-orm/core';
import { EncryptedType } from '@common/database/encrypted.type';

/**
 * PROVIDER_REVOCATION_JOB — short-lived carrier for the provider credential so
 * revocation can retry AFTER identity purge (permanent-deletion decision 5 of
 * revision 2, Task 7). Created from the credential captured on
 * `user_oauth_identities` before that table is purged (Task 4/5).
 *
 * Standalone (does not extend BaseEntity) — no soft-delete/audit columns.
 * Carries no `userId` and no `providerUserId` (database reference).
 *
 * No FK on `deletionRequestId` — see the database reference, "FK policy for
 * the new tables": the revocation job must be able to outlive nothing and be
 * deleted independently; a restrict would couple two independently-bounded
 * retention policies. Indexed anyway — every cross-table id column in this
 * codebase carries one.
 */
export class ProviderRevocationJob {
  id!: string;
  deletionRequestId!: string;
  provider!: string;
  providerRefreshToken!: string;
  state!: string;
  attempts: number = 0;
  nextAttemptAt!: Date;
  expiresAt!: Date;
  lastError?: string | null;
}

export const providerRevocationJobSchema =
  new EntitySchema<ProviderRevocationJob>({
    class: ProviderRevocationJob,
    tableName: 'provider_revocation_jobs',
    checks: [
      {
        name: 'provider_revocation_jobs_state_check',
        expression: `"state" in ('pending', 'succeeded', 'abandoned')`,
      },
    ],
    indexes: [
      {
        name: 'provider_revocation_jobs_deletion_request_id_index',
        properties: ['deletionRequestId'],
      },
      {
        // Partial — the retry sweep only ever polls pending rows.
        name: 'provider_revocation_jobs_next_attempt_at_index',
        properties: ['nextAttemptAt'],
        where: `"state" = 'pending'`,
      },
      {
        name: 'provider_revocation_jobs_expires_at_index',
        properties: ['expiresAt'],
      },
    ],
    properties: {
      id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
      deletionRequestId: {
        type: 'uuid',
        fieldName: 'deletion_request_id',
      },
      provider: { type: 'text' },
      // A live provider credential, not a snapshot field — encrypted at rest
      // via EncryptedType (same treatment as user_oauth_identities).
      providerRefreshToken: {
        type: EncryptedType,
        columnType: 'text',
        fieldName: 'provider_refresh_token',
      },
      state: { type: 'text' },
      attempts: { type: 'integer', default: 0 },
      nextAttemptAt: { type: 'Date', fieldName: 'next_attempt_at' },
      expiresAt: { type: 'Date', fieldName: 'expires_at' },
      lastError: { type: 'text', fieldName: 'last_error', nullable: true },
    },
  });
