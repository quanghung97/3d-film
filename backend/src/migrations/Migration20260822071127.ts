import { Migration } from '@mikro-orm/migrations';

export class Migration20260822071127 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "synastry_profiles" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "name" varchar(255) not null, "birth_date" varchar(255) not null, "birth_time" varchar(255) null, "birth_city" text not null, "timezone" varchar(255) not null, "latitude" real null, "longitude" real null, "gender" varchar(255) not null, "sexual_orientation" varchar(255) null, "status" varchar(255) not null default 'active', primary key ("id"));`);
    this.addSql(`create index "synastry_profiles_user_id_index" on "synastry_profiles" ("user_id");`);

    this.addSql(`create table "synastry_turns" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "wallet_id" uuid not null, "profile_id" uuid not null, "compatibility_id" text not null, "compatibility_type" varchar(255) not null, "status" varchar(255) not null default 'pending', "result_text" text null, "answered_at" timestamptz null, primary key ("id"));`);
    this.addSql(`create index "synastry_turns_user_id_index" on "synastry_turns" ("user_id");`);
    this.addSql(`create index "synastry_turns_wallet_id_index" on "synastry_turns" ("wallet_id");`);
    this.addSql(`create index "synastry_turns_profile_id_index" on "synastry_turns" ("profile_id");`);

    this.addSql(`create table "synastry_wallets" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "turns_remaining" int not null default 0, "profiles_used" int not null default 0, "last_topup_at" timestamptz null, "content_locked" boolean not null default false, primary key ("id"));`);
    this.addSql(`alter table "synastry_wallets" add constraint "synastry_wallets_user_id_unique" unique ("user_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "synastry_profiles" cascade;`);
    this.addSql(`drop table if exists "synastry_turns" cascade;`);
    this.addSql(`drop table if exists "synastry_wallets" cascade;`);
  }

}
