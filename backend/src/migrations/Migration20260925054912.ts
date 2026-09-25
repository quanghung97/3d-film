import { Migration } from '@mikro-orm/migrations';

export class Migration20260925054912 extends Migration {
  override up(): void | Promise<void> {
    this.addSql(
      `alter table "synastry_turns" add "interpretation_length" varchar(255) null;`,
    );
  }

  override down(): void | Promise<void> {
    this.addSql(
      `alter table "synastry_turns" drop column "interpretation_length";`,
    );
  }
}
