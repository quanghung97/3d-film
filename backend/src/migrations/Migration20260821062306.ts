import { Migration } from '@mikro-orm/migrations';

export class Migration20260821062306 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "birth_data" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "owner_user_id" uuid null, "owner_profile_id" uuid null, "birth_date" date not null, "birth_time" time(0) null, "birth_city" text not null, "timezone" varchar(255) not null, "time_verified" boolean not null default false, "customer_id" text null, "chart_id" text null, primary key ("id"));`);
    this.addSql(`alter table "birth_data" add constraint "birth_data_owner_user_id_unique" unique ("owner_user_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "birth_data" cascade;`);
  }

}
