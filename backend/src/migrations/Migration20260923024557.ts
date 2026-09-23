import { Migration } from '@mikro-orm/migrations';

export class Migration20260923024557 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`do $$ begin if exists (select 1 from "synastry_profiles" where "birth_time" is null limit 1) then raise exception 'Synastry profile migration requires non-null birth_time'; end if; end $$;`);
    this.addSql(`alter table "synastry_profiles" alter column "birth_time" set not null;`);

    this.addSql(`alter table "synastry_turns" add "envelope_opened_at" timestamptz null, add "content_locked" boolean not null default false;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "synastry_profiles" alter column "birth_time" drop not null;`);

    this.addSql(`alter table "synastry_turns" drop column "envelope_opened_at", drop column "content_locked";`);
  }

}
