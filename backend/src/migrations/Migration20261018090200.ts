import { Migration } from '@mikro-orm/migrations';

/** Additive ephemeral coordination; no existing interpretation rows change. */
export class Migration20261018090200 extends Migration {
  override up(): void {
    this.addSql(`create table "life_map_generation_leases" (
      "key" varchar(64) not null,
      "owner" uuid not null,
      "lease_until" timestamptz not null,
      constraint "life_map_generation_leases_pkey" primary key ("key")
    );`);
  }

  override down(): void {
    this.addSql('drop table if exists "life_map_generation_leases";');
  }
}
