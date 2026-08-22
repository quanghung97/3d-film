import { Migration } from '@mikro-orm/migrations';

export class Migration20260822011235 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" add "current_latitude" real null, add "current_longitude" real null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" drop column "current_latitude", drop column "current_longitude";`);
  }

}
