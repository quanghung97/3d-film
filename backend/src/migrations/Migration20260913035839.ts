import { Migration } from '@mikro-orm/migrations';

export class Migration20260913035839 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "subscriptions" add "last_store_reconciled_at" timestamptz null;`);
    this.addSql(`create index "subscriptions_reconciliation_due_index" on "subscriptions" ("last_store_reconciled_at", "id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index "subscriptions_reconciliation_due_index";`);
    this.addSql(`alter table "subscriptions" drop column "last_store_reconciled_at";`);
  }

}
