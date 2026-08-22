import { Migration } from '@mikro-orm/migrations';

export class Migration20260822160000 extends Migration {
  override async up(): Promise<void> {
    // Idempotent: e2e's `orm.schema.update()` may already have created this
    // column in a dev DB, so only add it if it is genuinely absent.
    const existing = await this.execute(
      `select column_name from information_schema.columns where table_name = 'birth_data' and column_name = 'chart_result'`,
    );
    if (existing.length === 0) {
      this.addSql(`alter table "birth_data" add "chart_result" jsonb null;`);
    }
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "birth_data" drop column "chart_result";`);
  }
}
