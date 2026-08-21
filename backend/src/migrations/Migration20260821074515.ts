import { Migration } from '@mikro-orm/migrations';

export class Migration20260821074515 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "birth_data" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "owner_user_id" uuid null, "owner_profile_id" uuid null, "birth_date" date not null, "birth_time" time(0) null, "birth_city" text not null, "timezone" varchar(255) not null, "time_verified" boolean not null default false, "customer_id" text null, "chart_id" text null, primary key ("id"));`);
    this.addSql(`alter table "birth_data" add constraint "birth_data_owner_user_id_unique" unique ("owner_user_id");`);

    this.addSql(`create table "consents" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "consent_type" text not null, "granted" boolean not null, "granted_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "consents_user_id_index" on "consents" ("user_id");`);

    this.addSql(`create table "device_tokens" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "token" text not null, "platform" varchar(255) not null, "last_used_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "device_tokens_user_id_index" on "device_tokens" ("user_id");`);
    this.addSql(`alter table "device_tokens" add constraint "device_tokens_token_unique" unique ("token");`);

    this.addSql(`create table "interests" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "interest_key" text not null, primary key ("id"));`);
    this.addSql(`create index "interests_user_id_index" on "interests" ("user_id");`);

    this.addSql(`create table "notifications" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "type" varchar(255) not null, "title" text not null, "body" text not null, "data" jsonb null, "status" varchar(255) not null, "read_at" timestamptz null, "sent_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "notifications_user_id_status_created_at_index" on "notifications" ("user_id", "status", "created_at");`);

    this.addSql(`create table "notification_settings" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "type" varchar(255) not null, "time" varchar(255) not null, "enabled" boolean not null default true, primary key ("id"));`);

    this.addSql(`create table "outbox_messages" ("id" uuid not null default gen_random_uuid(), "type" varchar(255) not null, "payload" jsonb not null, "status" varchar(255) not null default 'PENDING', "attempts" int not null default 0, "last_error" text null, "created_at" timestamptz not null default now(), "sent_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "outbox_messages_status_created_at_index" on "outbox_messages" ("status", "created_at");`);

    this.addSql(`create table "plans" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "name" varchar(255) not null, "slug" varchar(255) not null, "price_monthly" int not null default 0, "price_yearly" int not null default 0, "features" jsonb not null default '{}', "sort_order" int not null default 0, "product_refs" jsonb null, primary key ("id"));`);
    this.addSql(`alter table "plans" add constraint "plans_slug_unique" unique ("slug");`);

    this.addSql(`create table "quota_counters" ("key" varchar(255) not null, "count" int not null default 0, primary key ("key"));`);

    this.addSql(`create table "subscriptions" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" varchar(255) not null, "plan_id" varchar(255) not null, "provider" varchar(255) not null, "provider_subscription_id" varchar(255) not null, "status" varchar(255) not null, "current_period_start" timestamptz not null, "current_period_end" timestamptz not null, "trial_start" timestamptz null, "trial_end" timestamptz null, "product_ref" varchar(255) null, "auto_renewing" boolean not null default true, "raw_receipt" text null, "previous_receipt" text null, "refund_reason" varchar(255) null, "refunded_at" timestamptz null, "offer_identifier" varchar(255) null, primary key ("id"));`);
    this.addSql(`create index "subscriptions_user_id_status_index" on "subscriptions" ("user_id", "status");`);
    this.addSql(`alter table "subscriptions" add constraint "subscription_provider_id_unique" unique ("provider", "provider_subscription_id");`);

    this.addSql(`create table "subscription_ownership_logs" ("id" uuid not null default gen_random_uuid(), "subscription_id" varchar(255) null, "provider" varchar(255) not null, "provider_subscription_id" varchar(255) not null, "from_user_id" varchar(255) null, "to_user_id" varchar(255) null, "reason" varchar(255) not null, "occurred_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`create index "subscription_ownership_logs_provider_provider_subs_1a300_index" on "subscription_ownership_logs" ("provider", "provider_subscription_id", "occurred_at");`);
    this.addSql(`create index "subscription_ownership_logs_to_user_id_index" on "subscription_ownership_logs" ("to_user_id");`);

    this.addSql(`create table "throttle_hits" ("key" varchar(255) not null, "expires_at" timestamptz not null, "count" int not null default 1, primary key ("key"));`);

    this.addSql(`create table "users" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "email" varchar(255) null, "auth_provider" varchar(255) not null, "provider_user_id" varchar(255) not null, "language" varchar(255) not null, "timezone" varchar(255) not null default 'UTC', "gender" text null, "sexual_orientation" text null, "preferred_interpretation_style" text not null default 'beginner_friendly', "preferred_interpretation_length" text not null default 'brief', "access_mode" text not null default 'journal', "onboarding_completed" boolean not null default false, "journal_ai_optin" boolean not null default false, "journal_pin_hash" text null, "aha_consumed" boolean not null default false, "last_active_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "users_email_index" on "users" ("email");`);
    this.addSql(`alter table "users" add constraint "users_auth_provider_provider_user_id_unique" unique ("auth_provider", "provider_user_id");`);

    this.addSql(`create table "user_onboardings" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "entry_mode" text not null, "selected_interest" text not null, "birth_time_known" boolean not null, "tos_accepted" boolean not null, "finance_disclaimer_shown" boolean not null, "completed_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`alter table "user_onboardings" add constraint "user_onboardings_user_id_unique" unique ("user_id");`);

    this.addSql(`create table "webhook_events" ("id" uuid not null default gen_random_uuid(), "provider" varchar(255) not null, "event_id" varchar(255) not null, "event_type" varchar(255) null, "received_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`alter table "webhook_events" add constraint "webhook_event_provider_event_id_unique" unique ("provider", "event_id");`);

    this.addSql(`create table "worker_failed_jobs" ("id" uuid not null default gen_random_uuid(), "type" varchar(255) not null, "queue_url" text not null, "message_id" varchar(255) not null, "payload" jsonb not null, "error" text not null, "failed_at" timestamptz not null default now(), "retried_at" timestamptz null, primary key ("id"));`);
    this.addSql(`alter table "worker_failed_jobs" add constraint "worker_failed_jobs_queue_msg_unique" unique ("queue_url", "message_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "birth_data" cascade;`);
    this.addSql(`drop table if exists "consents" cascade;`);
    this.addSql(`drop table if exists "device_tokens" cascade;`);
    this.addSql(`drop table if exists "interests" cascade;`);
    this.addSql(`drop table if exists "notifications" cascade;`);
    this.addSql(`drop table if exists "notification_settings" cascade;`);
    this.addSql(`drop table if exists "outbox_messages" cascade;`);
    this.addSql(`drop table if exists "plans" cascade;`);
    this.addSql(`drop table if exists "quota_counters" cascade;`);
    this.addSql(`drop table if exists "subscriptions" cascade;`);
    this.addSql(`drop table if exists "subscription_ownership_logs" cascade;`);
    this.addSql(`drop table if exists "throttle_hits" cascade;`);
    this.addSql(`drop table if exists "users" cascade;`);
    this.addSql(`drop table if exists "user_onboardings" cascade;`);
    this.addSql(`drop table if exists "webhook_events" cascade;`);
    this.addSql(`drop table if exists "worker_failed_jobs" cascade;`);
  }

}
