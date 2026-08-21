import { Migration } from '@mikro-orm/migrations';

export class Migration20260821092615 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "life_events" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "calendar_day_id" uuid null, "source" varchar(255) not null, "description" text not null, "event_date" date not null, "ai_memory_eligible" boolean not null default false, primary key ("id"));`);
    this.addSql(`create index "life_events_user_id_index" on "life_events" ("user_id");`);

    this.addSql(`create table "rectification_events" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "session_id" uuid not null, "event_text" text not null, "event_date" date not null, primary key ("id"));`);
    this.addSql(`create index "rectification_events_session_id_index" on "rectification_events" ("session_id");`);

    this.addSql(`create table "rectification_sessions" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "status" varchar(255) not null default 'collecting', "is_first" boolean not null, "re_rect_quota_used" int not null default 0, "time_range_limit" jsonb not null, "search_window" jsonb null, "question_count" int not null default 0, "proposed_times" jsonb not null default '[]', "selected_time_id" uuid null, "first_applied_at" timestamptz null, "free_swap_until" date null, "engine_session_id" text null, primary key ("id"));`);
    this.addSql(`create index "rectification_sessions_user_id_index" on "rectification_sessions" ("user_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "life_events" cascade;`);
    this.addSql(`drop table if exists "rectification_events" cascade;`);
    this.addSql(`drop table if exists "rectification_sessions" cascade;`);
  }

}
