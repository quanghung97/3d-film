import { Migration } from '@mikro-orm/migrations';

export class Migration20261013044800_NotificationIntents extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "notifications" add "dedup_key" text null, add "due_at" timestamptz null, add "next_dispatch_at" timestamptz null, add "push_dispatched_at" timestamptz null;`);
    this.addSql(`create index "notifications_status_next_dispatch_at_due_at_index" on "notifications" ("status", "next_dispatch_at", "due_at") where "push_dispatched_at" is null;`);
    this.addSql(`alter table "notifications" add constraint "notifications_user_id_dedup_key_unique" unique ("user_id", "dedup_key");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index "notifications_status_next_dispatch_at_due_at_index";`);
    this.addSql(`alter table "notifications" drop constraint "notifications_user_id_dedup_key_unique";`);
    this.addSql(`alter table "notifications" drop column "dedup_key", drop column "due_at", drop column "next_dispatch_at", drop column "push_dispatched_at";`);
  }


}
