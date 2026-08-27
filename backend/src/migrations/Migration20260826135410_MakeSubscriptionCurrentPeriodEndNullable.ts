import { Migration } from '@mikro-orm/migrations';

export class Migration20260826135410_MakeSubscriptionCurrentPeriodEndNullable extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "subscriptions" alter column "current_period_end" drop not null;`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "subscriptions" alter column "current_period_end" set not null;`);
  }

}
