import { Migration } from '@mikro-orm/migrations';

export class Migration20261030063604_CalendarMonthCache extends Migration {
  override up(): void {
    this.addSql(`create table "calendar_month_caches" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "cache_key" text not null, "request" jsonb not null, "result" jsonb null, "next_attempt_at" timestamptz null, "last_attempt_at" timestamptz null, "attempts" int not null default 0, "priority" int not null default 0, "expires_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "calendar_month_caches_user_id_index" on "calendar_month_caches" ("user_id");`);
    this.addSql(`create index "calendar_month_caches_priority_next_attempt_at_id_index" on "calendar_month_caches" ("priority", "next_attempt_at", "id") where "next_attempt_at" is not null;`);
    this.addSql(`create index "calendar_month_caches_last_attempt_at_index" on "calendar_month_caches" ("last_attempt_at");`);
    this.addSql(`create index "calendar_month_caches_expires_at_index" on "calendar_month_caches" ("expires_at");`);
    this.addSql(`alter table "calendar_month_caches" add constraint "calendar_month_caches_cache_key_unique" unique ("cache_key");`);
    this.addSql(`alter table "calendar_month_caches" add constraint "calendar_month_caches_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;`);
  }

  override down(): void {
    this.addSql(`drop table if exists "calendar_month_caches" cascade;`);
  }
}
