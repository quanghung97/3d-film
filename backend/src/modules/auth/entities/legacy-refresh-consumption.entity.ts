import { EntitySchema } from '@mikro-orm/core';

/**
 * LEGACY_REFRESH_CONSUMPTION — one-time bridge ledger for pre-`auth_sessions`
 * refresh tokens (permanent-deletion decision 11, Task 2). A valid legacy
 * refresh token presented during the bridge window is exchanged once into a
 * fresh `auth_sessions` row; `sha256(legacyToken)` is recorded here so a
 * replay can be detected and the resulting session family revoked.
 *
 * Standalone (does not extend BaseEntity) — no soft-delete/audit columns.
 * Whole table is dropped at the end of the bridge window (Task 13/M4).
 *
 * `sessionId` is indexed even though the database reference's terse index
 * list only names two indexes for this table — it is a cross-table id
 * (`auth_sessions.id`) and every existing FK-like column in this codebase
 * carries one (see `database-schema-management`).
 */
export class LegacyRefreshConsumption {
  id!: string;
  legacyTokenHash!: Buffer;
  sessionId!: string;
  consumedAt!: Date;
  expiresAt!: Date;
}

export const legacyRefreshConsumptionSchema =
  new EntitySchema<LegacyRefreshConsumption>({
    class: LegacyRefreshConsumption,
    tableName: 'legacy_refresh_consumptions',
    uniques: [
      {
        // Replay detection.
        name: 'legacy_refresh_consumptions_legacy_token_hash_unique',
        properties: ['legacyTokenHash'],
      },
    ],
    indexes: [
      {
        name: 'legacy_refresh_consumptions_expires_at_index',
        properties: ['expiresAt'],
      },
      {
        name: 'legacy_refresh_consumptions_session_id_index',
        properties: ['sessionId'],
      },
    ],
    properties: {
      id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
      legacyTokenHash: { type: 'Buffer', fieldName: 'legacy_token_hash' },
      sessionId: { type: 'uuid', fieldName: 'session_id' },
      consumedAt: { type: 'Date', fieldName: 'consumed_at' },
      expiresAt: { type: 'Date', fieldName: 'expires_at' },
    },
  });
