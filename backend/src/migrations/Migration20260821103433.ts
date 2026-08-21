import { Migration } from '@mikro-orm/migrations';

export class Migration20260821103433 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "calendar_days" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "day" date not null, "has_journal" boolean not null default false, "has_event" boolean not null default false, "has_alert" boolean not null default false, primary key ("id"));`);
    this.addSql(`alter table "calendar_days" add constraint "calendar_days_user_id_day_unique" unique ("user_id", "day");`);

    this.addSql(`create table "journal_entries" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "calendar_day_id" uuid not null, "body" text not null, "entry_timestamp" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "journal_entries_user_id_entry_timestamp_index" on "journal_entries" ("user_id", "entry_timestamp");`);

    this.addSql(`alter table "users" add "journal_pin_locked_until" timestamptz null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "calendar_days" cascade;`);
    this.addSql(`drop table if exists "journal_entries" cascade;`);

    this.addSql(`alter table "users" drop column "journal_pin_locked_until";`);
  }

}
