import { Migration } from '@mikro-orm/migrations';

export class Migration20261016140000_PeriodCacheLanguage extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "birth_data" add "chart_result_language" text null;`);

    this.addSql(`alter table "notification_period_caches" add "language" text null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "birth_data" drop column "chart_result_language";`);

    this.addSql(`alter table "notification_period_caches" drop column "language";`);
  }

}
