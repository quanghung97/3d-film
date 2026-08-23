import { Migration } from '@mikro-orm/migrations';

export class Migration20260823025628 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "interpretations" drop constraint "interpretations_unique_cache_key";`);
    this.addSql(`alter table "interpretations" add "mode" varchar(255) not null default 'vedic';`);
    this.addSql(`alter table "interpretations" add constraint "interpretations_unique_cache_key" unique ("user_id", "domain", "time_scope", "scope_date", "mode", "interpretation_style", "interpretation_length");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "interpretations" drop constraint "interpretations_unique_cache_key";`);
    this.addSql(`alter table "interpretations" drop column "mode";`);
    this.addSql(`alter table "interpretations" add constraint "interpretations_unique_cache_key" unique ("user_id", "domain", "time_scope", "scope_date", "interpretation_style", "interpretation_length");`);
  }

}
