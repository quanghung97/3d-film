import { Migration } from '@mikro-orm/migrations';

export class Migration20260922140330_AllowNullSubscriptionOwnerForAccountDeletion extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "subscriptions" alter column "user_id" drop not null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "subscriptions" alter column "user_id" set not null;`);
  }

}
