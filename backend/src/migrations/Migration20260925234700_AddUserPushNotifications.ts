import { Migration } from '@mikro-orm/migrations';

export class Migration20260925234700_AddUserPushNotifications extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "users" add "push_notifications_enabled" boolean not null default true;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "users" drop column "push_notifications_enabled";`);
  }

}
