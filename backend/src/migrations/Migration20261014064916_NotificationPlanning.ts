import { Migration } from '@mikro-orm/migrations';

export class Migration20261014064916_NotificationPlanning extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "notification_period_caches" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "cache_key" text not null, "result" jsonb not null, "expires_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "notification_period_caches_expires_at_index" on "notification_period_caches" ("expires_at");`);
    this.addSql(`alter table "notification_period_caches" add constraint "notification_period_caches_cache_key_unique" unique ("cache_key");`);

    this.addSql(`create table "notification_upcoming_caches" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "cache_key" text not null, "cards" jsonb not null, "expires_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "notification_upcoming_caches_user_id_index" on "notification_upcoming_caches" ("user_id");`);
    this.addSql(`create index "notification_upcoming_caches_expires_at_index" on "notification_upcoming_caches" ("expires_at");`);
    this.addSql(`alter table "notification_upcoming_caches" add constraint "notification_upcoming_caches_cache_key_unique" unique ("cache_key");`);

    this.addSql(`alter table "notification_upcoming_caches" add constraint "notification_upcoming_caches_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;`);

    this.addSql(`alter table "users" add "notification_next_plan_at" timestamptz null default now(), add "notification_plan_version" int not null default 0, add "notification_plan_lease_token" uuid null, add "notification_plan_lease_until" timestamptz null, add "notification_plan_started_at" timestamptz null;`);
    this.addSql(`create index "users_notification_next_plan_at_id_index" on "users" ("notification_next_plan_at", "id") where "notification_next_plan_at" is not null and "deleted_at" is null and "deletion_state" = 'active';`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "notification_period_caches" cascade;`);
    this.addSql(`drop table if exists "notification_upcoming_caches" cascade;`);

    this.addSql(`drop index "users_notification_next_plan_at_id_index";`);
    this.addSql(`alter table "users" drop column "notification_next_plan_at", drop column "notification_plan_version", drop column "notification_plan_lease_token", drop column "notification_plan_lease_until", drop column "notification_plan_started_at";`);
  }

}
