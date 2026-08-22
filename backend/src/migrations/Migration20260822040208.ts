import { Migration } from '@mikro-orm/migrations';

export class Migration20260822040208 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "users" add "life_map_home_visited" boolean not null default false;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "users" drop column "life_map_home_visited";`);
  }

}
