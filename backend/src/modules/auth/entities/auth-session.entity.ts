import { EntitySchema } from '@mikro-orm/core';

/**
 * AUTH_SESSION — server-side refresh-token family with rotation + revocation
 * (permanent-deletion decision 7, Task 2). `id` is the JWT `sid`.
 *
 * Standalone (does not extend BaseEntity) — no soft-delete/audit columns.
 *
 * No epoch anywhere in this design — see the database reference, "Session
 * model". Revocation is represented by the row itself (`revokedAt`/
 * `revokedReason`); rotation creates a new row rather than incrementing the
 * old one. `familyId` is copied across every rotation in a chain so a
 * replayed (already-rotated) refresh token can revoke the whole family with
 * one indexed statement.
 *
 * `rotatedFrom` is retained for forensics only — nothing on the request path
 * walks it, so it deliberately carries no index.
 *
 * No FK on `userId` — an `on delete cascade` would make the `users` row
 * deletion do implicit work, and the design forbids relying on cascades for
 * account purge (every removal must be an explicit, verified registry step).
 * See the database reference, "FK policy for the new tables".
 */
export class AuthSession {
  id!: string;
  userId!: string;
  familyId!: string;
  installationId?: string | null;
  refreshTokenHash!: Buffer;
  expiresAt!: Date;
  revokedAt?: Date | null;
  revokedReason?: string | null;
  rotatedFrom?: string | null;
  lastUsedAt?: Date | null;
}

export const authSessionSchema = new EntitySchema<AuthSession>({
  class: AuthSession,
  tableName: 'auth_sessions',
  uniques: [
    {
      name: 'auth_sessions_refresh_token_hash_unique',
      properties: ['refreshTokenHash'],
    },
  ],
  indexes: [
    { name: 'auth_sessions_user_id_index', properties: ['userId'] },
    {
      name: 'auth_sessions_installation_id_index',
      properties: ['installationId'],
    },
    // Global (all-device) invalidation: `UPDATE ... WHERE user_id = ? AND
    // revoked_at IS NULL` — the index above serves it.
    { name: 'auth_sessions_family_id_index', properties: ['familyId'] },
    // Family-wide reuse revocation: `UPDATE ... WHERE family_id = ? AND
    // revoked_at IS NULL` — one indexed statement, no chain-walk.
    { name: 'auth_sessions_expires_at_index', properties: ['expiresAt'] },
  ],
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    userId: { type: 'uuid', fieldName: 'user_id' },
    familyId: { type: 'uuid', fieldName: 'family_id' },
    installationId: {
      type: 'text',
      fieldName: 'installation_id',
      nullable: true,
    },
    refreshTokenHash: { type: 'Buffer', fieldName: 'refresh_token_hash' },
    expiresAt: { type: 'Date', fieldName: 'expires_at' },
    revokedAt: { type: 'Date', fieldName: 'revoked_at', nullable: true },
    revokedReason: {
      type: 'text',
      fieldName: 'revoked_reason',
      nullable: true,
    },
    rotatedFrom: { type: 'uuid', fieldName: 'rotated_from', nullable: true },
    lastUsedAt: { type: 'Date', fieldName: 'last_used_at', nullable: true },
  },
});
