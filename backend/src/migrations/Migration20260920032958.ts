import { Migration } from '@mikro-orm/migrations';

export class Migration20260920032958 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "rectification_events" add "author" varchar(255) not null default 'user';`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "rectification_events" drop column "author";`);
  }

}
