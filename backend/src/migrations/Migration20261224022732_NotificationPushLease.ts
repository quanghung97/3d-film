import { Migration } from '@mikro-orm/migrations';

export class Migration20261224022732_NotificationPushLease extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "notifications" add "push_lease_token" uuid null, add "push_lease_until" timestamptz null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "notifications" drop column "push_lease_token", drop column "push_lease_until";`);
  }

}
