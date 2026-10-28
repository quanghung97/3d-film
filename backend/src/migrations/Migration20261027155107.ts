import { Migration } from '@mikro-orm/migrations';

export class Migration20261027155107 extends Migration {
  override up(): void | Promise<void> {
    this.addSql(`alter table "synastry_turns" add "progress_percent" int not null default 0;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "synastry_turns" drop column "progress_percent";`);
  }
}
