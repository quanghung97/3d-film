import { EntitySchema } from '@mikro-orm/core';

/**
 * QUOTA_SUBJECT — an opaque quota identity that outlives a `users` row
 * (permanent-deletion decision 8).
 *
 * Standalone (does not extend BaseEntity) — it needs no soft-delete/audit
 * columns, mirroring OutboxMessage/WorkerFailedJob.
 *
 * `purgeAfter` is nullable, and NULL is the normal state: it means "attached
 * to a live account, never expires". It is set only when the owning account
 * enters `deletion_pending`, to the end of the longest quota window still
 * needing carryover. See the database reference, "Quota subject lifetime".
 */
export class QuotaSubject {
  id!: string;
  purgeAfter?: Date | null;
  createdAt!: Date;
  updatedAt!: Date;
}

export const quotaSubjectSchema = new EntitySchema<QuotaSubject>({
  class: QuotaSubject,
  tableName: 'quota_subjects',
  indexes: [
    // Partial — the sweep only ever looks at subjects with a finite window;
    // NULL (the common case, a live-account-owned subject) is never scanned.
    {
      name: 'quota_subjects_purge_after_index',
      properties: ['purgeAfter'],
      where: '"purge_after" is not null',
    },
  ],
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    purgeAfter: { type: 'Date', fieldName: 'purge_after', nullable: true },
    createdAt: {
      type: 'Date',
      fieldName: 'created_at',
      defaultRaw: 'now()',
      onCreate: () => new Date(),
    },
    updatedAt: {
      type: 'Date',
      fieldName: 'updated_at',
      defaultRaw: 'now()',
      onCreate: () => new Date(),
      onUpdate: () => new Date(),
    },
  },
});
