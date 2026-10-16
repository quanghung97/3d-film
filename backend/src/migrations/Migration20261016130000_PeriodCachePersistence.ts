import { Migration } from '@mikro-orm/migrations';

export class Migration20261016130000_PeriodCachePersistence extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "birth_data" add "chart_result_expires_at" timestamptz null;`);

    this.addSql(`alter table "notification_period_caches" add "user_id" uuid null;`);
    this.addSql(`alter table "notification_period_caches" add constraint "notification_period_caches_user_id_foreign" foreign key ("user_id") references "users" ("id") on delete cascade;`);
    this.addSql(`create index "notification_period_caches_user_id_index" on "notification_period_caches" ("user_id");`);
  }

  override down(): void | Promise<void> {
    // Owned natal responses must not become shared rows after owner removal.
    this.addSql(`delete from "notification_period_caches" where "user_id" is not null;`);
    this.addSql(`alter table "notification_period_caches" drop constraint "notification_period_caches_user_id_foreign";`);

    this.addSql(`alter table "birth_data" drop column "chart_result_expires_at";`);

    this.addSql(`drop index "notification_period_caches_user_id_index";`);
    this.addSql(`alter table "notification_period_caches" drop column "user_id";`);
  }

}
