import { Migration } from '@mikro-orm/migrations';

export class Migration20260822153242 extends Migration {

  override async up(): Promise<void> {
    // Idempotent: e2e's `orm.schema.update()` may already have created these
    // columns in a dev DB, so only add them if they are genuinely absent.
    const existing = await this.execute(
      `select column_name from information_schema.columns where table_name = 'synastry_turns' and column_name = 'result'`,
    );
    if (existing.length === 0) {
      this.addSql(
        `alter table "synastry_turns" add "result" jsonb null, add "dasha_timeline" jsonb null;`,
      );
    }
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "synastry_turns" drop column "result", drop column "dasha_timeline";`);
  }

}
