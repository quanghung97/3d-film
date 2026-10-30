import { Migration } from '@mikro-orm/migrations';

export class Migration20260925052231 extends Migration {
  override up(): void | Promise<void> {
    this.addSql(
      `alter table "synastry_profiles" add "astrology_mode" varchar(255) not null default 'western';`,
    );
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "synastry_profiles" drop column "astrology_mode";`);
  }
}
