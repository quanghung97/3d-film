import { Migration } from '@mikro-orm/migrations';

export class Migration20260824043001 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "reminder_sends" ("id" uuid not null default gen_random_uuid(), "user_id" uuid not null, "notification_type" text not null, "scheduled_local_date" date not null, "created_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`alter table "reminder_sends" add constraint "reminder_sends_user_type_date_unique" unique ("user_id", "notification_type", "scheduled_local_date");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "reminder_sends" cascade;`);
  }

}
