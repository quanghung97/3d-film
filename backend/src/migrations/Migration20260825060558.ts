import { Migration } from '@mikro-orm/migrations';

export class Migration20260825060558 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "aha_moments" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "content" text not null, "issued_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "aha_moments_user_id_index" on "aha_moments" ("user_id");`);

    this.addSql(`create table "ask_reports" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "ask_turn_id" uuid not null, "reason" text not null, primary key ("id"));`);
    this.addSql(`create index "ask_reports_ask_turn_id_index" on "ask_reports" ("ask_turn_id");`);

    this.addSql(`create table "ask_sessions" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "session_date" date not null, primary key ("id"));`);
    this.addSql(`alter table "ask_sessions" add constraint "ask_sessions_user_id_session_date_unique" unique ("user_id", "session_date");`);

    this.addSql(`create table "ask_turns" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "session_id" uuid not null, "question" text not null, "answer" text null, "status" varchar(255) not null default 'pending', "crisis_safe_mode" boolean not null default false, "mode" varchar(255) not null default 'vedic', "envelope_opened_at" timestamptz null, "answered_at" timestamptz null, "current_latitude" real null, "current_longitude" real null, "persona_id" varchar(255) null, "language" varchar(255) null, primary key ("id"));`);
    this.addSql(`create index "ask_turns_session_id_index" on "ask_turns" ("session_id");`);

    this.addSql(`create table "birth_data" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "owner_user_id" uuid null, "owner_profile_id" uuid null, "birth_date" date not null, "birth_time" time(0) null, "birth_city" text not null, "timezone" varchar(255) not null, "latitude" real null, "longitude" real null, "time_verified" boolean not null default false, "customer_id" text null, "chart_id" text null, "chart_result" jsonb null, primary key ("id"));`);
    this.addSql(`alter table "birth_data" add constraint "birth_data_owner_user_id_unique" unique ("owner_user_id");`);

    this.addSql(`create table "calendar_days" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "day" date not null, "has_journal" boolean not null default false, "has_event" boolean not null default false, "has_alert" boolean not null default false, primary key ("id"));`);
    this.addSql(`alter table "calendar_days" add constraint "calendar_days_user_id_day_unique" unique ("user_id", "day");`);

    this.addSql(`create table "consents" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "consent_type" text not null, "granted" boolean not null, "granted_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "consents_user_id_index" on "consents" ("user_id");`);

    this.addSql(`create table "device_tokens" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "token" text not null, "platform" varchar(255) not null, "last_used_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "device_tokens_user_id_index" on "device_tokens" ("user_id");`);
    this.addSql(`alter table "device_tokens" add constraint "device_tokens_token_unique" unique ("token");`);

    this.addSql(`create table "interests" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "interest_key" text not null, primary key ("id"));`);
    this.addSql(`create index "interests_user_id_index" on "interests" ("user_id");`);

    this.addSql(`create table "interpretations" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "domain" varchar(255) not null, "time_scope" varchar(255) not null, "scope_date" timestamptz not null, "mode" varchar(255) not null, "persona_id" varchar(255) null, "language" varchar(255) null, "interpretation_style" text not null, "interpretation_length" text not null, "content" text not null, "source_cycle" jsonb null, "generated_at" timestamptz not null, "engine_session_id" varchar(255) null, primary key ("id"));`);
    this.addSql(`create index "interpretations_user_id_domain_scope_date_index" on "interpretations" ("user_id", "domain", "scope_date");`);
    this.addSql(`alter table "interpretations" add constraint "interpretations_unique_cache_key" unique ("user_id", "domain", "time_scope", "scope_date", "mode", "interpretation_style", "interpretation_length", "persona_id", "language");`);

    this.addSql(`create table "journal_entries" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "calendar_day_id" uuid not null, "body" text not null, "entry_timestamp" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "journal_entries_user_id_entry_timestamp_index" on "journal_entries" ("user_id", "entry_timestamp");`);

    this.addSql(`create table "life_events" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "calendar_day_id" uuid null, "source" varchar(255) not null, "description" text not null, "event_date" date not null, "ai_memory_eligible" boolean not null default false, primary key ("id"));`);
    this.addSql(`create index "life_events_user_id_index" on "life_events" ("user_id");`);

    this.addSql(`create table "notifications" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "type" varchar(255) not null, "title" text not null, "body" text not null, "data" jsonb null, "status" varchar(255) not null, "read_at" timestamptz null, "sent_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "notifications_user_id_status_created_at_index" on "notifications" ("user_id", "status", "created_at");`);

    this.addSql(`create table "notification_settings" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "type" varchar(255) not null, "time" varchar(255) not null, "enabled" boolean not null default true, primary key ("id"));`);
    this.addSql(`create index "notification_settings_enabled_user_id_type_index" on "notification_settings" ("enabled", "user_id", "type");`);

    this.addSql(`create table "outbox_messages" ("id" uuid not null default gen_random_uuid(), "type" varchar(255) not null, "payload" jsonb not null, "status" varchar(255) not null default 'PENDING', "attempts" int not null default 0, "last_error" text null, "created_at" timestamptz not null default now(), "sent_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "outbox_messages_status_created_at_index" on "outbox_messages" ("status", "created_at");`);

    this.addSql(`create table "plans" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "name" varchar(255) not null, "slug" varchar(255) not null, "price_monthly" int not null default 0, "price_yearly" int not null default 0, "features" jsonb not null default '{}', "sort_order" int not null default 0, "product_refs" jsonb null, primary key ("id"));`);
    this.addSql(`alter table "plans" add constraint "plans_slug_unique" unique ("slug");`);

    this.addSql(`create table "quota_counters" ("key" varchar(255) not null, "count" int not null default 0, primary key ("key"));`);

    this.addSql(`create table "rectification_events" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "session_id" uuid not null, "event_text" text not null, "event_date" date not null, primary key ("id"));`);
    this.addSql(`create index "rectification_events_session_id_index" on "rectification_events" ("session_id");`);

    this.addSql(`create table "rectification_sessions" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "status" varchar(255) not null default 'collecting', "is_first" boolean not null, "re_rect_quota_used" int not null default 0, "time_range_limit" jsonb not null, "search_window" jsonb null, "question_count" int not null default 0, "proposed_times" jsonb not null default '[]', "selected_time_id" uuid null, "first_applied_at" timestamptz null, "free_swap_until" date null, "engine_session_id" text null, primary key ("id"));`);
    this.addSql(`create index "rectification_sessions_user_id_index" on "rectification_sessions" ("user_id");`);

    this.addSql(`create table "reminder_sends" ("id" uuid not null default gen_random_uuid(), "user_id" uuid not null, "notification_type" text not null, "scheduled_local_date" date not null, "created_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`alter table "reminder_sends" add constraint "reminder_sends_user_type_date_unique" unique ("user_id", "notification_type", "scheduled_local_date");`);

    this.addSql(`create table "subscriptions" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" varchar(255) not null, "plan_id" varchar(255) not null, "provider" varchar(255) not null, "provider_subscription_id" varchar(255) not null, "status" varchar(255) not null, "current_period_start" timestamptz not null, "current_period_end" timestamptz not null, "trial_start" timestamptz null, "trial_end" timestamptz null, "product_ref" varchar(255) null, "auto_renewing" boolean not null default true, "raw_receipt" text null, "previous_receipt" text null, "refund_reason" varchar(255) null, "refunded_at" timestamptz null, "offer_identifier" varchar(255) null, primary key ("id"));`);
    this.addSql(`create index "subscriptions_user_id_status_index" on "subscriptions" ("user_id", "status");`);
    this.addSql(`create index "subscriptions_status_current_period_end_index" on "subscriptions" ("status", "current_period_end");`);
    this.addSql(`create index "subscriptions_status_updated_at_index" on "subscriptions" ("status", "updated_at");`);
    this.addSql(`alter table "subscriptions" add constraint "subscription_provider_id_unique" unique ("provider", "provider_subscription_id");`);

    this.addSql(`create table "subscription_ownership_logs" ("id" uuid not null default gen_random_uuid(), "subscription_id" varchar(255) null, "provider" varchar(255) not null, "provider_subscription_id" varchar(255) not null, "from_user_id" varchar(255) null, "to_user_id" varchar(255) null, "reason" varchar(255) not null, "occurred_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`create index "subscription_ownership_logs_provider_provider_subs_1a300_index" on "subscription_ownership_logs" ("provider", "provider_subscription_id", "occurred_at");`);
    this.addSql(`create index "subscription_ownership_logs_to_user_id_index" on "subscription_ownership_logs" ("to_user_id");`);

    this.addSql(`create table "synastry_profiles" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "name" varchar(255) not null, "birth_date" varchar(255) not null, "birth_time" varchar(255) null, "birth_city" text not null, "timezone" varchar(255) not null, "latitude" real null, "longitude" real null, "gender" varchar(255) not null, "sexual_orientation" varchar(255) null, "status" varchar(255) not null default 'active', primary key ("id"));`);
    this.addSql(`create index "synastry_profiles_user_id_index" on "synastry_profiles" ("user_id");`);

    this.addSql(`create table "synastry_turns" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "wallet_id" uuid not null, "profile_id" uuid not null, "compatibility_id" text not null, "compatibility_type" varchar(255) not null, "status" varchar(255) not null default 'pending', "result_text" text null, "result" jsonb null, "dasha_timeline" jsonb null, "answered_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "synastry_turns_user_id_index" on "synastry_turns" ("user_id");`);
    this.addSql(`create index "synastry_turns_wallet_id_index" on "synastry_turns" ("wallet_id");`);
    this.addSql(`create index "synastry_turns_profile_id_index" on "synastry_turns" ("profile_id");`);

    this.addSql(`create table "synastry_wallets" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "turns_remaining" int not null default 0, "profiles_used" int not null default 0, "last_topup_at" timestamptz null, "content_locked" boolean not null default false, primary key ("id"));`);
    this.addSql(`alter table "synastry_wallets" add constraint "synastry_wallets_user_id_unique" unique ("user_id");`);

    this.addSql(`create table "throttle_hits" ("key" varchar(255) not null, "expires_at" timestamptz not null, "count" int not null default 1, primary key ("key"));`);

    this.addSql(`create table "users" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "email" varchar(255) null, "language" varchar(255) not null, "name" varchar(255) null, "avatar_url" varchar(255) null, "timezone" varchar(255) not null default 'UTC', "role" varchar(255) not null default 'user', "gender" text null, "sexual_orientation" text null, "preferred_interpretation_style" text not null default 'beginner_friendly', "preferred_interpretation_length" text not null default 'brief', "access_mode" text not null default 'journal', "onboarding_completed" boolean not null default false, "journal_ai_optin" boolean not null default false, "journal_pin_hash" text null, "journal_pin_locked_until" timestamptz null, "aha_consumed" boolean not null default false, "last_active_at" timestamptz null, "life_map_home_visited" boolean not null default false, primary key ("id"));`);
    this.addSql(`create index "users_email_index" on "users" ("email");`);
    this.addSql(`create index "users_deleted_at_index" on "users" ("deleted_at");`);

    this.addSql(`create table "user_oauth_identities" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "provider" varchar(255) not null, "provider_user_id" varchar(255) not null, "email" varchar(255) null, "email_verified" boolean null, "display_name" varchar(255) null, "first_name" varchar(255) null, "last_name" varchar(255) null, "avatar_url" varchar(255) null, "locale" varchar(255) null, "last_used_at" timestamptz null, "metadata" jsonb null, primary key ("id"));`);
    this.addSql(`create index "user_oauth_identities_user_id_index" on "user_oauth_identities" ("user_id");`);
    this.addSql(`alter table "user_oauth_identities" add constraint "user_oauth_identities_provider_provider_user_id_unique" unique ("provider", "provider_user_id");`);

    this.addSql(`create table "user_onboardings" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "entry_mode" text not null, "selected_interest" text not null, "birth_time_known" boolean not null, "tos_accepted" boolean not null, "finance_disclaimer_shown" boolean not null, "completed_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`alter table "user_onboardings" add constraint "user_onboardings_user_id_unique" unique ("user_id");`);

    this.addSql(`create table "webhook_events" ("id" uuid not null default gen_random_uuid(), "provider" varchar(255) not null, "event_id" varchar(255) not null, "event_type" varchar(255) null, "received_at" timestamptz not null default now(), primary key ("id"));`);
    this.addSql(`create index "webhook_events_received_at_index" on "webhook_events" ("received_at");`);
    this.addSql(`alter table "webhook_events" add constraint "webhook_event_provider_event_id_unique" unique ("provider", "event_id");`);

    this.addSql(`create table "worker_failed_jobs" ("id" uuid not null default gen_random_uuid(), "type" varchar(255) not null, "queue_url" text not null, "message_id" varchar(255) not null, "payload" jsonb not null, "error" text not null, "failed_at" timestamptz not null default now(), "retried_at" timestamptz null, primary key ("id"));`);
    this.addSql(`alter table "worker_failed_jobs" add constraint "worker_failed_jobs_queue_msg_unique" unique ("queue_url", "message_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "aha_moments" cascade;`);
    this.addSql(`drop table if exists "ask_reports" cascade;`);
    this.addSql(`drop table if exists "ask_sessions" cascade;`);
    this.addSql(`drop table if exists "ask_turns" cascade;`);
    this.addSql(`drop table if exists "birth_data" cascade;`);
    this.addSql(`drop table if exists "calendar_days" cascade;`);
    this.addSql(`drop table if exists "consents" cascade;`);
    this.addSql(`drop table if exists "device_tokens" cascade;`);
    this.addSql(`drop table if exists "interests" cascade;`);
    this.addSql(`drop table if exists "interpretations" cascade;`);
    this.addSql(`drop table if exists "journal_entries" cascade;`);
    this.addSql(`drop table if exists "life_events" cascade;`);
    this.addSql(`drop table if exists "notifications" cascade;`);
    this.addSql(`drop table if exists "notification_settings" cascade;`);
    this.addSql(`drop table if exists "outbox_messages" cascade;`);
    this.addSql(`drop table if exists "plans" cascade;`);
    this.addSql(`drop table if exists "quota_counters" cascade;`);
    this.addSql(`drop table if exists "rectification_events" cascade;`);
    this.addSql(`drop table if exists "rectification_sessions" cascade;`);
    this.addSql(`drop table if exists "reminder_sends" cascade;`);
    this.addSql(`drop table if exists "subscriptions" cascade;`);
    this.addSql(`drop table if exists "subscription_ownership_logs" cascade;`);
    this.addSql(`drop table if exists "synastry_profiles" cascade;`);
    this.addSql(`drop table if exists "synastry_turns" cascade;`);
    this.addSql(`drop table if exists "synastry_wallets" cascade;`);
    this.addSql(`drop table if exists "throttle_hits" cascade;`);
    this.addSql(`drop table if exists "users" cascade;`);
    this.addSql(`drop table if exists "user_oauth_identities" cascade;`);
    this.addSql(`drop table if exists "user_onboardings" cascade;`);
    this.addSql(`drop table if exists "webhook_events" cascade;`);
    this.addSql(`drop table if exists "worker_failed_jobs" cascade;`);
  }

}
