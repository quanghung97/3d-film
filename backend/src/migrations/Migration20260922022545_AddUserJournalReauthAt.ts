import { Migration } from '@mikro-orm/migrations';

/**
 * F04 Journal — one-shot proof-of-reauth for forgot-PIN (`resetPin`). Nullable
 * with no backfill: an existing row simply has no stamp, which reads as "has
 * not re-authenticated", so every user goes through the IdP re-auth the first
 * time they reset a PIN after this ships. Written only by
 * AuthService.social(), cleared only by JournalService.resetPin().
 *
 * Deliberately unindexed: the column is only ever read via an already-loaded
 * User row (find-by-PK), never as a query predicate.
 */
export class Migration20260922022545_AddUserJournalReauthAt extends Migration {
  override up(): void | Promise<void> {
    this.addSql(`alter table "users" add "journal_reauth_at" timestamptz null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "users" drop column "journal_reauth_at";`);
  }
}
