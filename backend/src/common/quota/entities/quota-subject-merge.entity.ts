import { EntitySchema } from '@mikro-orm/core';

/**
 * QUOTA_SUBJECT_MERGE — bounded idempotency ledger for subject merges
 * (approved case C, Task 3c). Records that two quota identities belonged to
 * one person, so it is persistent pseudonymous linkage: registry-governed
 * (`DataDisposition.DELETE`) and bounded like everything else, not an
 * invisible internal detail. See the database reference, "Merge ledger
 * lifecycle".
 *
 * Standalone (does not extend BaseEntity) — deliberately stores only two
 * subject ids and two timestamps; no user_id, provider, alias hash, or
 * counter values.
 *
 * No FK on `losingSubjectId`/`survivingSubjectId` — either named subject may
 * already be gone by the time this row is read (the purge deletes the ledger
 * row directly when either subject it names is purged; see the database
 * reference).
 */
export class QuotaSubjectMerge {
  id!: string;
  losingSubjectId!: string;
  survivingSubjectId!: string;
  mergedAt!: Date;
  expiresAt!: Date;
}

export const quotaSubjectMergeSchema = new EntitySchema<QuotaSubjectMerge>({
  class: QuotaSubjectMerge,
  tableName: 'quota_subject_merges',
  uniques: [
    {
      // Idempotency key: a subject can be retired once, which is what makes
      // a repeated merge a no-op.
      name: 'quota_subject_merges_losing_subject_id_unique',
      properties: ['losingSubjectId'],
    },
  ],
  indexes: [
    {
      name: 'quota_subject_merges_expires_at_index',
      properties: ['expiresAt'],
    },
    // The residue check locates ledger rows by
    // `losing_subject_id IN (subjects) OR surviving_subject_id IN (subjects)`
    // — index both sides of that predicate.
    {
      name: 'quota_subject_merges_surviving_subject_id_index',
      properties: ['survivingSubjectId'],
    },
  ],
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    losingSubjectId: { type: 'uuid', fieldName: 'losing_subject_id' },
    survivingSubjectId: { type: 'uuid', fieldName: 'surviving_subject_id' },
    mergedAt: { type: 'Date', fieldName: 'merged_at' },
    expiresAt: { type: 'Date', fieldName: 'expires_at' },
  },
});
