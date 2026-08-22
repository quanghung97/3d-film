import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';

/**
 * AHA_MOMENT — the single onboarding/rectification "aha" narrative (F05). One
 * row per user, generated once (idempotent — guarded by `users.aha_consumed`).
 * `content` is encrypted at rest (PRIN-006).
 */
export class AhaMoment extends BaseEntity {
  userId!: string;
  /** Encrypted at rest via EncryptedType (PRIN-006); never returned as plaintext. */
  content!: string;
  /** When the aha moment was issued. */
  issuedAt!: Date;
}

export const ahaMomentSchema = new EntitySchema<AhaMoment, BaseEntity>({
  class: AhaMoment,
  extends: baseEntitySchema,
  tableName: 'aha_moments',
  indexes: [{ properties: ['userId'], name: 'aha_moments_user_id_index' }],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    content: { type: EncryptedType, columnType: 'text', fieldName: 'content' },
    issuedAt: { type: 'Date', fieldName: 'issued_at' },
  },
});
