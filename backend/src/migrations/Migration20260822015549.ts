import { Migration } from '@mikro-orm/migrations';

export class Migration20260822015549 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" add "mode" varchar(255) not null default 'vedic';`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" drop column "mode";`);
  }

}
