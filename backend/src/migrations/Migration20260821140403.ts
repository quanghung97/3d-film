import { Migration } from '@mikro-orm/migrations';

export class Migration20260821140403 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "birth_data" add "latitude" real null, add "longitude" real null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "birth_data" drop column "latitude", drop column "longitude";`);
  }

}
