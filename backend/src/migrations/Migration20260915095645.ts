import { Migration } from '@mikro-orm/migrations';

export class Migration20260915095645 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "conversations" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "engine_session_id" text null, "mode" varchar(255) not null, "persona_id" varchar(255) not null, "language" varchar(255) not null, "current_latitude" real not null, "current_longitude" real not null, "title" text not null, "last_message_at" timestamptz not null, "last_read_at" timestamptz null, "next_ordinal" int not null default 1, "initial_client_message_id" uuid not null, primary key ("id"));`);
    this.addSql(`create index "conversations_user_id_last_message_at_id_index" on "conversations" ("user_id", "last_message_at" DESC, "id" DESC);`);
    this.addSql(`alter table "conversations" add constraint "conversations_user_id_initial_client_message_id_unique" unique ("user_id", "initial_client_message_id");`);

    this.addSql(`create table "messages" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "conversation_id" uuid not null, "role" varchar(255) not null, "ordinal" int not null, "content" text not null default '', "status" varchar(255) not null default 'queued', "reply_to_message_id" uuid null, "client_message_id" uuid null, "quota_state" varchar(255) null, "quota_key" text null, "lease_until" timestamptz null, "attempt_count" int not null default 0, "dispatch_attempts" int not null default 0, "next_dispatch_at" timestamptz null, "last_dispatch_error" text null, "failure_code" text null, "latest_event_sequence" int not null default 0, "completed_at" timestamptz null, "failed_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "messages_conversation_id_ordinal_index" on "messages" ("conversation_id", "ordinal");`);
    this.addSql(`create index "messages_status_lease_until_index" on "messages" ("status", "lease_until");`);
    this.addSql(`create index "messages_status_next_dispatch_at_id_index" on "messages" ("status", "next_dispatch_at", "id");`);
    this.addSql(`alter table "messages" add constraint "messages_conversation_id_ordinal_unique" unique ("conversation_id", "ordinal");`);
    this.addSql(`create unique index "messages_conversation_id_client_message_id_unique" on "messages" ("conversation_id", "client_message_id") where "client_message_id" is not null;`);
    this.addSql(`create unique index "messages_conversation_id_active_assistant_unique" on "messages" ("conversation_id") where "role" = 'assistant' and "status" in ('queued', 'generating');`);

    this.addSql(`create table "message_reports" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "assistant_message_id" uuid not null, "reason" text not null, primary key ("id"));`);
    this.addSql(`create index "message_reports_assistant_message_id_index" on "message_reports" ("assistant_message_id");`);

    this.addSql(`create table "stream_events" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "assistant_message_id" uuid not null, "sequence" int not null, "kind" varchar(255) not null, "payload" jsonb not null, primary key ("id"));`);
    this.addSql(`create index "stream_events_assistant_message_id_sequence_index" on "stream_events" ("assistant_message_id", "sequence");`);
    this.addSql(`alter table "stream_events" add constraint "stream_events_assistant_message_id_sequence_unique" unique ("assistant_message_id", "sequence");`);

    this.addSql(`drop table if exists "ask_conversations" cascade;`);
    this.addSql(`drop table if exists "ask_messages" cascade;`);
    this.addSql(`drop table if exists "ask_reports" cascade;`);
    this.addSql(`drop table if exists "ask_stream_events" cascade;`);

    this.addSql(`alter table "users" rename column "ask_mode" to "conversation_mode";`);
    this.addSql(`alter table "users" rename column "ask_persona_id" to "conversation_persona_id";`);

  }

  override down(): void | Promise<void> {
    this.addSql(`create table "ask_conversations" ("created_at" timestamptz(6) not null, "created_by" varchar(255) null, "current_latitude" real not null, "current_longitude" real not null, "deleted_at" timestamptz(6) null, "engine_session_id" text null, "id" uuid not null default gen_random_uuid(), "initial_client_message_id" uuid not null, "language" varchar(255) not null, "last_message_at" timestamptz(6) not null, "last_read_at" timestamptz(6) null, "mode" varchar(255) not null, "next_ordinal" int not null default 1, "persona_id" varchar(255) not null, "title" text not null, "updated_at" timestamptz(6) not null, "updated_by" varchar(255) null, "user_id" uuid not null, primary key ("id"));`);
    this.addSql(`alter table "ask_conversations" add constraint "ask_conversations_user_id_initial_client_message_id_unique" unique ("user_id", "initial_client_message_id");`);
    this.addSql(`create index "ask_conversations_user_id_last_message_at_id_index" on "ask_conversations" ("user_id", "last_message_at" DESC, "id");`);

    this.addSql(`create table "ask_messages" ("attempt_count" int not null default 0, "client_message_id" uuid null, "completed_at" timestamptz(6) null, "content" text not null default '', "conversation_id" uuid not null, "created_at" timestamptz(6) not null, "created_by" varchar(255) null, "deleted_at" timestamptz(6) null, "dispatch_attempts" int not null default 0, "failed_at" timestamptz(6) null, "failure_code" text null, "id" uuid not null default gen_random_uuid(), "last_dispatch_error" text null, "latest_event_sequence" int not null default 0, "lease_until" timestamptz(6) null, "next_dispatch_at" timestamptz(6) null, "ordinal" int not null, "quota_key" text null, "quota_state" varchar(255) null, "reply_to_message_id" uuid null, "role" varchar(255) not null, "status" varchar(255) not null default 'queued', "updated_at" timestamptz(6) not null, "updated_by" varchar(255) null, primary key ("id"));`);
    this.addSql(`create unique index "ask_messages_conversation_id_active_assistant_unique" on "ask_messages" ("conversation_id") where ((role)::text = 'assistant'::text) AND ((status)::text = ANY ((ARRAY['queued'::character varying, 'generating'::character varying])::text[]));`);
    this.addSql(`create unique index "ask_messages_conversation_id_client_message_id_unique" on "ask_messages" ("conversation_id", "client_message_id") where client_message_id IS NOT NULL;`);
    this.addSql(`create index "ask_messages_conversation_id_ordinal_index" on "ask_messages" ("conversation_id", "ordinal");`);
    this.addSql(`alter table "ask_messages" add constraint "ask_messages_conversation_id_ordinal_unique" unique ("conversation_id", "ordinal");`);
    this.addSql(`create index "ask_messages_status_lease_until_index" on "ask_messages" ("status", "lease_until");`);
    this.addSql(`create index "ask_messages_status_next_dispatch_at_id_index" on "ask_messages" ("status", "next_dispatch_at", "id");`);

    this.addSql(`create table "ask_reports" ("assistant_message_id" uuid not null, "created_at" timestamptz(6) not null, "created_by" varchar(255) null, "deleted_at" timestamptz(6) null, "id" uuid not null default gen_random_uuid(), "reason" text not null, "updated_at" timestamptz(6) not null, "updated_by" varchar(255) null, primary key ("id"));`);
    this.addSql(`create index "ask_reports_assistant_message_id_index" on "ask_reports" ("assistant_message_id");`);

    this.addSql(`create table "ask_stream_events" ("assistant_message_id" uuid not null, "created_at" timestamptz(6) not null, "created_by" varchar(255) null, "deleted_at" timestamptz(6) null, "id" uuid not null default gen_random_uuid(), "kind" varchar(255) not null, "payload" jsonb not null, "sequence" int not null, "updated_at" timestamptz(6) not null, "updated_by" varchar(255) null, primary key ("id"));`);
    this.addSql(`create index "ask_stream_events_assistant_message_id_sequence_index" on "ask_stream_events" ("assistant_message_id", "sequence");`);
    this.addSql(`alter table "ask_stream_events" add constraint "ask_stream_events_assistant_message_id_sequence_unique" unique ("assistant_message_id", "sequence");`);

    this.addSql(`drop table if exists "conversations" cascade;`);
    this.addSql(`drop table if exists "messages" cascade;`);
    this.addSql(`drop table if exists "message_reports" cascade;`);
    this.addSql(`drop table if exists "stream_events" cascade;`);

    this.addSql(`alter table "users" rename column "conversation_mode" to "ask_mode";`);
    this.addSql(`alter table "users" rename column "conversation_persona_id" to "ask_persona_id";`);
  }

}
