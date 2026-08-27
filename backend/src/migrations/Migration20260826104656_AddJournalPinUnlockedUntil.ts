import { Migration } from '@mikro-orm/migrations';

export class Migration20260826104656_AddJournalPinUnlockedUntil extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "users" add "journal_pin_unlocked_until" timestamptz null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "users" drop column "journal_pin_unlocked_until";`);
  }

}
