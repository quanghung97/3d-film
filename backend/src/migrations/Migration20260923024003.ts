import { Migration } from '@mikro-orm/migrations';

export class Migration20260923024003 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`do $$ begin if exists (select 1 from "synastry_turns" limit 1) then raise exception 'Synastry turn migration requires an empty synastry_turns table'; end if; end $$;`);
    this.addSql(`alter table "synastry_turns" rename column "compatibility_type" to "astrology_mode";`);
    this.addSql(`alter table "synastry_turns" alter column "astrology_mode" set default 'western';`);
    this.addSql(`alter table "synastry_turns" add "relationship_intent" varchar(255) not null, add "dasha_window_preset" varchar(255) not null default '3y';`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "synastry_turns" drop column "relationship_intent", drop column "dasha_window_preset";`);
    this.addSql(`alter table "synastry_turns" alter column "astrology_mode" drop default;`);
    this.addSql(`alter table "synastry_turns" rename column "astrology_mode" to "compatibility_type";`);
  }

}
