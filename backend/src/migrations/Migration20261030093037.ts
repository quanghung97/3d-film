import { Migration } from '@mikro-orm/migrations';

export class Migration20261030093037 extends Migration {

  override up(): void | Promise<void> {
    this.addSql('alter table "rectification_sessions" add column "quota_key" text null;');
  }

  override down(): void | Promise<void> {
    this.addSql('alter table "rectification_sessions" drop column "quota_key";');
  }

}
