import { Migration } from '@mikro-orm/migrations';

export class Migration20260915080755 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "ask_conversations" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "engine_session_id" text null, "mode" varchar(255) not null, "persona_id" varchar(255) not null, "language" varchar(255) not null, "current_latitude" real not null, "current_longitude" real not null, "title" text not null, "last_message_at" timestamptz not null, "last_read_at" timestamptz null, "next_ordinal" int not null default 1, "initial_client_message_id" uuid not null, primary key ("id"));`);
    this.addSql(`create index "ask_conversations_user_id_last_message_at_id_index" on "ask_conversations" ("user_id", "last_message_at" DESC, "id" DESC);`);
    this.addSql(`alter table "ask_conversations" add constraint "ask_conversations_user_id_initial_client_message_id_unique" unique ("user_id", "initial_client_message_id");`);

    this.addSql(`create table "ask_messages" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "conversation_id" uuid not null, "role" varchar(255) not null, "ordinal" int not null, "content" text not null default '', "status" varchar(255) not null default 'queued', "reply_to_message_id" uuid null, "client_message_id" uuid null, "quota_state" varchar(255) null, "quota_key" text null, "lease_until" timestamptz null, "attempt_count" int not null default 0, "dispatch_attempt_count" int not null default 0, "next_dispatch_at" timestamptz null, "failure_code" text null, "latest_event_sequence" int not null default 0, "completed_at" timestamptz null, "failed_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "ask_messages_conversation_id_ordinal_index" on "ask_messages" ("conversation_id", "ordinal");`);
    this.addSql(`create index "ask_messages_status_lease_until_index" on "ask_messages" ("status", "lease_until");`);
    this.addSql(`create index "ask_messages_status_next_dispatch_at_id_index" on "ask_messages" ("status", "next_dispatch_at", "id");`);
    this.addSql(`alter table "ask_messages" add constraint "ask_messages_conversation_id_ordinal_unique" unique ("conversation_id", "ordinal");`);
    this.addSql(`create unique index "ask_messages_conversation_id_client_message_id_unique" on "ask_messages" ("conversation_id", "client_message_id") where "client_message_id" is not null;`);

    this.addSql(`create table "ask_stream_events" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "assistant_message_id" uuid not null, "sequence" int not null, "kind" varchar(255) not null, "payload" jsonb not null, primary key ("id"));`);
    this.addSql(`create index "ask_stream_events_assistant_message_id_sequence_index" on "ask_stream_events" ("assistant_message_id", "sequence");`);
    this.addSql(`alter table "ask_stream_events" add constraint "ask_stream_events_assistant_message_id_sequence_unique" unique ("assistant_message_id", "sequence");`);

    this.addSql(`drop table if exists "ask_sessions" cascade;`);
    this.addSql(`drop table if exists "ask_turns" cascade;`);

    this.addSql(`drop index "ask_reports_ask_turn_id_index";`);
    this.addSql(`alter table "ask_reports" rename column "ask_turn_id" to "assistant_message_id";`);
    this.addSql(`create index "ask_reports_assistant_message_id_index" on "ask_reports" ("assistant_message_id");`);

    this.addSql(`alter table "users" add "ask_mode" varchar(255) not null default 'western', add "ask_persona_id" varchar(255) not null default 'digital-soulmate';`);
  }

  override down(): void | Promise<void> {
    this.addSql(`create table "ask_sessions" ("created_at" timestamptz(6) not null, "created_by" varchar(255) null, "deleted_at" timestamptz(6) null, "id" uuid not null default gen_random_uuid(), "session_date" date not null, "updated_at" timestamptz(6) not null, "updated_by" varchar(255) null, "user_id" uuid not null, primary key ("id"));`);
    this.addSql(`alter table "ask_sessions" add constraint "ask_sessions_user_id_session_date_unique" unique ("user_id", "session_date");`);

    this.addSql(`create table "ask_turns" ("answer" text null, "answered_at" timestamptz(6) null, "created_at" timestamptz(6) not null, "created_by" varchar(255) null, "current_latitude" real null, "current_longitude" real null, "deleted_at" timestamptz(6) null, "envelope_opened_at" timestamptz(6) null, "id" uuid not null default gen_random_uuid(), "language" varchar(255) null, "mode" varchar(255) not null default 'vedic', "persona_id" varchar(255) null, "question" text not null, "session_id" uuid not null, "status" varchar(255) not null default 'pending', "updated_at" timestamptz(6) not null, "updated_by" varchar(255) null, primary key ("id"));`);
    this.addSql(`create index "ask_turns_session_id_index" on "ask_turns" ("session_id");`);

    this.addSql(`drop table if exists "ask_conversations" cascade;`);
    this.addSql(`drop table if exists "ask_messages" cascade;`);
    this.addSql(`drop table if exists "ask_stream_events" cascade;`);

    this.addSql(`drop index "ask_reports_assistant_message_id_index";`);
    this.addSql(`alter table "ask_reports" rename column "assistant_message_id" to "ask_turn_id";`);
    this.addSql(`create index "ask_reports_ask_turn_id_index" on "ask_reports" ("ask_turn_id");`);

    this.addSql(`alter table "users" drop column "ask_mode", drop column "ask_persona_id";`);
  }

}
