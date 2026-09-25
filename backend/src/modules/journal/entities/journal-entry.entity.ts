import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { EncryptedType } from '@common/database/encrypted.type';

/**
 * JOURNAL_ENTRY — a single private journal entry (F04, REQ-JOUR-002). `body` is
 * encrypted at rest via EncryptedType (AES-256-GCM, PRIN-006 / NFR-01.1) and
 * transparently decrypted on read. HARD DELETE only — no soft-delete column.
 */
export class JournalEntry extends BaseEntity {
  userId!: string;
  calendarDayId!: string;
  /** Encrypted at rest via EncryptedType; never stored/returned as plaintext. */
  body!: string;
  /**
   * Optional entry title, encrypted at rest like `body`. Nullable because every
   * entry created before the column existed has none — the client falls back to
   * the first line of `body` for those. `null` is also how an update clears a
   * previously-set title.
   */
  title?: string | null;
  /** Server-set timestamp of the entry (no backdate — REQ-JOUR-03). */
  entryTimestamp!: Date;
}

export const journalEntrySchema = new EntitySchema<JournalEntry, BaseEntity>({
  class: JournalEntry,
  extends: baseEntitySchema,
  tableName: 'journal_entries',
  indexes: [
    {
      name: 'journal_entries_user_id_entry_timestamp_index',
      properties: ['userId', 'entryTimestamp'],
    },
    // HIGH-10: deleteEntry() counts remaining entries by calendarDayId alone
    // (no userId in that filter) to decide whether to clear the day's
    // has_journal marker — without this index that count is a full table scan.
    {
      name: 'journal_entries_calendar_day_id_index',
      properties: ['calendarDayId'],
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    calendarDayId: { type: 'uuid', fieldName: 'calendar_day_id' },
    body: { type: EncryptedType, fieldName: 'body' },
    title: { type: EncryptedType, fieldName: 'title', nullable: true },
    entryTimestamp: { type: 'Date', fieldName: 'entry_timestamp' },
  },
});
