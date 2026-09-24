import { EntitySchema } from '@mikro-orm/core';

/** A single PIN-unlocked lease per auth-session family. No PIN or plaintext content. */
export class JournalLease {
  familyId!: string;
  userId!: string;
  leaseId!: string;
  expiresAt!: Date;
}

export const journalLeaseSchema = new EntitySchema<JournalLease>({
  class: JournalLease,
  tableName: 'journal_leases',
  indexes: [{ name: 'journal_leases_user_id_index', properties: ['userId'] }],
  properties: {
    familyId: { type: 'uuid', fieldName: 'family_id', primary: true },
    userId: { type: 'uuid', fieldName: 'user_id' },
    leaseId: { type: 'uuid', fieldName: 'lease_id' },
    expiresAt: { type: 'Date', fieldName: 'expires_at' },
  },
});
