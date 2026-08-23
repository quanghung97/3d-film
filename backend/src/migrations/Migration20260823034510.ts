import { Migration } from '@mikro-orm/migrations';

export class Migration20260823034510 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" add "persona_id" varchar(255) null;`);

    this.addSql(`alter table "interpretations" drop constraint "interpretations_unique_cache_key";`);
    this.addSql(`alter table "interpretations" add "persona_id" varchar(255) null;`);
    this.addSql(`alter table "interpretations" add constraint "interpretations_unique_cache_key" unique ("user_id", "domain", "time_scope", "scope_date", "mode", "interpretation_style", "interpretation_length", "persona_id");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "ask_turns" drop column "persona_id";`);

    this.addSql(`alter table "interpretations" drop constraint "interpretations_unique_cache_key";`);
    this.addSql(`alter table "interpretations" drop column "persona_id";`);
    this.addSql(`alter table "interpretations" add constraint "interpretations_unique_cache_key" unique ("user_id", "domain", "time_scope", "scope_date", "mode", "interpretation_style", "interpretation_length");`);
  }

}
