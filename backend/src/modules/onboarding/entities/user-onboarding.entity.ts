import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * USER_ONBOARDING — the durable partial record for F02 onboarding. It is 1:1
 * with User (`userId`) and starts at the submitted Profile checkpoint.
 *
 * `entryMode` mirrors `User.accessMode` at completion time (`journal` when
 * `birthTimeKnown` is false, `life_map` otherwise, per REQ-BIRTH-001) — kept
 * as its own column per
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-database.md so
 * the onboarding record stays accurate even if `User.accessMode` changes
 * later (e.g. F03 rectification unlocking life_map for a journal-mode user).
 */
export class UserOnboarding extends BaseEntity {
  userId!: string;
  entryMode?: string; // 'journal' | 'life_map'
  selectedInterest?: string;
  birthTimeKnown?: boolean;
  tosAccepted?: boolean;
  financeDisclaimerShown?: boolean;
  completedAt?: Date;
  profileSubmittedAt?: Date;
  lastSubmittedCheckpoint?: string;
  readingLengthSubmittedAt?: Date;
}

export const userOnboardingSchema = new EntitySchema<
  UserOnboarding,
  BaseEntity
>({
  class: UserOnboarding,
  extends: baseEntitySchema,
  tableName: 'user_onboardings',
  uniques: [
    { properties: ['userId'], name: 'user_onboardings_user_id_unique' },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    entryMode: { type: 'text', fieldName: 'entry_mode', nullable: true },
    selectedInterest: {
      type: 'text',
      fieldName: 'selected_interest',
      nullable: true,
    },
    birthTimeKnown: {
      type: 'boolean',
      fieldName: 'birth_time_known',
      nullable: true,
    },
    tosAccepted: { type: 'boolean', fieldName: 'tos_accepted', nullable: true },
    financeDisclaimerShown: {
      type: 'boolean',
      fieldName: 'finance_disclaimer_shown',
      nullable: true,
    },
    completedAt: { type: 'Date', fieldName: 'completed_at', nullable: true },
    profileSubmittedAt: {
      type: 'Date',
      fieldName: 'profile_submitted_at',
      nullable: true,
    },
    lastSubmittedCheckpoint: {
      type: 'text',
      fieldName: 'last_submitted_checkpoint',
      nullable: true,
    },
    readingLengthSubmittedAt: {
      type: 'Date',
      fieldName: 'reading_length_submitted_at',
      nullable: true,
    },
  },
});
