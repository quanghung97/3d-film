import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * CONSENT — an auditable grant record (`consent_type` + `granted` +
 * `grantedAt`), one row per consent captured during F02 onboarding
 * (`tos`, `finance_disclaimer`). Row-per-consent (not booleans on `User`)
 * per docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md
 * so PRIN-007-style auditability extends to consent history, and so a future
 * consent type (e.g. `ai_journal`, already reserved in the living DB spec)
 * doesn't need a schema change.
 */
export class Consent extends BaseEntity {
  userId!: string;
  consentType!: string; // 'tos' | 'finance_disclaimer' (Wave 1); 'third_party' | 'ai_journal' reserved
  granted!: boolean;
  grantedAt!: Date;
}

export const consentSchema = new EntitySchema<Consent, BaseEntity>({
  class: Consent,
  extends: baseEntitySchema,
  tableName: 'consents',
  indexes: [{ properties: ['userId'], name: 'consents_user_id_index' }],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    consentType: { type: 'text', fieldName: 'consent_type' },
    granted: { type: 'boolean' },
    grantedAt: { type: 'Date', fieldName: 'granted_at' },
  },
});
