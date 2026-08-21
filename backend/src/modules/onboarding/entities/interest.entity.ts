import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * INTEREST — the topic(s) a user selected during F02 onboarding
 * (`selected_interest`). Modelled as its own row-per-interest table (rather
 * than a column on `User`) per
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md, even
 * though Wave 1 onboarding only ever writes one row per user (singular
 * `selected_interest` in the request) — multi-select is a documented future
 * extension the table shape already supports.
 */
export class Interest extends BaseEntity {
  userId!: string;
  interestKey!: string;
}

export const interestSchema = new EntitySchema<Interest, BaseEntity>({
  class: Interest,
  extends: baseEntitySchema,
  tableName: 'interests',
  indexes: [{ properties: ['userId'], name: 'interests_user_id_index' }],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    interestKey: { type: 'text', fieldName: 'interest_key' },
  },
});
