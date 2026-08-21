import { Migration } from '@mikro-orm/migrations';

export class Migration20260821111321 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "ask_reports" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "ask_turn_id" uuid not null, "reason" text not null, primary key ("id"));`);
    this.addSql(`create index "ask_reports_ask_turn_id_index" on "ask_reports" ("ask_turn_id");`);

    this.addSql(`create table "ask_sessions" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "session_date" date not null, primary key ("id"));`);
    this.addSql(`alter table "ask_sessions" add constraint "ask_sessions_user_id_session_date_unique" unique ("user_id", "session_date");`);

    this.addSql(`create table "ask_turns" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "session_id" uuid not null, "question" text not null, "answer" text null, "status" varchar(255) not null default 'pending', "crisis_safe_mode" boolean not null default false, "envelope_opened_at" timestamptz null, "answered_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "ask_turns_session_id_index" on "ask_turns" ("session_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "ask_reports" cascade;`);
    this.addSql(`drop table if exists "ask_sessions" cascade;`);
    this.addSql(`drop table if exists "ask_turns" cascade;`);
  }

}
