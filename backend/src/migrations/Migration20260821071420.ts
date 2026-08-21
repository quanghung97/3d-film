import { Migration } from '@mikro-orm/migrations';

export class Migration20260821071420 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "consents" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "consent_type" text not null, "granted" boolean not null, "granted_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "consents_user_id_index" on "consents" ("user_id");`);

    this.addSql(`create table "interests" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "interest_key" text not null, primary key ("id"));`);
    this.addSql(`create index "interests_user_id_index" on "interests" ("user_id");`);

    this.addSql(`create table "user_onboardings" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "entry_mode" text not null, "selected_interest" text not null, "birth_time_known" boolean not null, "tos_accepted" boolean not null, "finance_disclaimer_shown" boolean not null, "completed_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`alter table "user_onboardings" add constraint "user_onboardings_user_id_unique" unique ("user_id");`);

    this.addSql(`drop table if exists "user_profiles" cascade;`);

    this.addSql(`alter table "users" add "gender" text null, add "sexual_orientation" text null, add "preferred_interpretation_style" text not null default 'beginner_friendly', add "preferred_interpretation_length" text not null default 'brief', add "access_mode" text not null default 'journal', add "onboarding_completed" boolean not null default false, add "journal_ai_optin" boolean not null default false, add "journal_pin_hash" text null, add "aha_consumed" boolean not null default false, add "last_active_at" timestamptz null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`create table "user_profiles" ("created_at" timestamptz(6) not null, "created_by" varchar(255) null, "deleted_at" timestamptz(6) null, "id" uuid not null default gen_random_uuid(), "self_description" text null, "updated_at" timestamptz(6) not null, "updated_by" varchar(255) null, "user_id" uuid not null, primary key ("id"));`);
    this.addSql(`alter table "user_profiles" add constraint "user_profiles_user_id_unique" unique ("user_id");`);

    this.addSql(`drop table if exists "consents" cascade;`);
    this.addSql(`drop table if exists "interests" cascade;`);
    this.addSql(`drop table if exists "user_onboardings" cascade;`);

    this.addSql(`alter table "users" drop column "gender", drop column "sexual_orientation", drop column "preferred_interpretation_style", drop column "preferred_interpretation_length", drop column "access_mode", drop column "onboarding_completed", drop column "journal_ai_optin", drop column "journal_pin_hash", drop column "aha_consumed", drop column "last_active_at";`);
  }

}
