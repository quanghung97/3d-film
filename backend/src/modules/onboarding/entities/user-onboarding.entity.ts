import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * USER_ONBOARDING — the one-time record of how a user completed F02
 * onboarding. 1:1 with User (`userId`), written once by
 * `OnboardingService.complete()` inside the same transaction as the `User`
 * column updates, the `Interest`, and the `Consent` rows.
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
  entryMode!: string; // 'journal' | 'life_map'
  selectedInterest!: string;
  birthTimeKnown!: boolean;
  tosAccepted!: boolean;
  financeDisclaimerShown!: boolean;
  completedAt!: Date;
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
    entryMode: { type: 'text', fieldName: 'entry_mode' },
    selectedInterest: { type: 'text', fieldName: 'selected_interest' },
    birthTimeKnown: { type: 'boolean', fieldName: 'birth_time_known' },
    tosAccepted: { type: 'boolean', fieldName: 'tos_accepted' },
    financeDisclaimerShown: {
      type: 'boolean',
      fieldName: 'finance_disclaimer_shown',
    },
    completedAt: { type: 'Date', fieldName: 'completed_at' },
  },
});
