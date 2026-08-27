import { Migration } from '@mikro-orm/migrations';

export class Migration20260827040643 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "users" add "journal_pin_wrong_attempts" int not null default 0;`);
    this.addSql(`alter table "users" alter column "access_mode" drop default;`);
    this.addSql(`alter table "users" alter column "access_mode" drop not null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "users" drop column "journal_pin_wrong_attempts";`);
    this.addSql(`alter table "users" alter column "access_mode" set default 'journal';`);
    this.addSql(`alter table "users" alter column "access_mode" set not null;`);
  }

}
