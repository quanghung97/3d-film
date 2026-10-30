import { Migration } from '@mikro-orm/migrations';

export class Migration20261019015149_HomeUpcomingCache extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create table "home_upcoming_transit_caches" ("id" uuid not null default gen_random_uuid(), "created_at" timestamptz not null, "updated_at" timestamptz not null, "deleted_at" timestamptz null, "created_by" varchar(255) null, "updated_by" varchar(255) null, "user_id" uuid not null, "cache_key" text not null, "response" jsonb not null, "fetched_at" timestamptz not null, "expires_at" timestamptz not null, primary key ("id"));`);
    this.addSql(`create index "home_upcoming_transit_caches_user_id_index" on "home_upcoming_transit_caches" ("user_id");`);
    this.addSql(`create index "home_upcoming_transit_caches_expires_at_index" on "home_upcoming_transit_caches" ("expires_at");`);
    this.addSql(`alter table "home_upcoming_transit_caches" add constraint "home_upcoming_transit_caches_cache_key_unique" unique ("cache_key");`);

    this.addSql(`alter table "home_upcoming_transit_caches" add constraint "home_upcoming_transit_caches_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;`);

  }

  override down(): void | Promise<void> {
    this.addSql(`drop table if exists "home_upcoming_transit_caches" cascade;`);

  }

}
