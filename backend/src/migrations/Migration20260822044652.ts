import { Migration } from '@mikro-orm/migrations';

export class Migration20260822044652 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "aha_moments" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "content" text not null, "issued_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "aha_moments_user_id_index" on "aha_moments" ("user_id");`);

    this.addSql(`create table "interpretations" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "domain" varchar(255) not null, "time_scope" varchar(255) not null, "scope_date" timestamptz not null, "interpretation_style" text not null, "interpretation_length" text not null, "content" text not null, "source_cycle" jsonb null, "generated_at" timestamptz not null, "engine_session_id" varchar(255) null, primary key ("id"));`);
    this.addSql(`create index "interpretations_user_id_domain_scope_date_index" on "interpretations" ("user_id", "domain", "scope_date");`);
    this.addSql(`alter table "interpretations" add constraint "interpretations_unique_cache_key" unique ("user_id", "domain", "time_scope", "scope_date", "interpretation_style", "interpretation_length");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "aha_moments" cascade;`);
    this.addSql(`drop table if exists "interpretations" cascade;`);
  }

}
