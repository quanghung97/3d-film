import { Migration } from '@mikro-orm/migrations';

export class Migration20260923025614 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`do $$ begin if exists (select 1 from "synastry_profiles" where "latitude" is null or "longitude" is null limit 1) then raise exception 'Synastry profile migration requires non-null coordinates'; end if; end $$;`);
    this.addSql(`alter table "synastry_profiles" alter column "latitude" set not null;`);
    this.addSql(`alter table "synastry_profiles" alter column "longitude" set not null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "synastry_profiles" alter column "latitude" drop not null;`);
    this.addSql(`alter table "synastry_profiles" alter column "longitude" drop not null;`);
  }

}
