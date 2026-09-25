import { Migration } from '@mikro-orm/migrations';

/**
 * F04 Journal — optional entry title (D-1). Nullable with no backfill: every
 * row written before this column has no title, and the client falls back to the
 * first line of `body` for those. Stored as `text` because EncryptedType holds
 * ciphertext (AES-256-GCM, PRIN-006), which is longer than the 120-character
 * plaintext limit the DTO enforces and is not searchable or indexable.
 */
export class Migration20260921025316_AddJournalEntryTitle extends Migration {
  override up(): void | Promise<void> {
    this.addSql(`alter table "journal_entries" add "title" text null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "journal_entries" drop column "title";`);
  }
}
