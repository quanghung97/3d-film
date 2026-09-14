import { Migration } from '@mikro-orm/migrations';

export class Migration20260913161727 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "subscription_transaction_events" alter column "store_snapshot_at" drop not null;`);

    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_store_snapshot_check";`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_store_snapshot_check" check (
        "lineage_id" is null
        or (
          "latest_transaction_id" is not null
          and "store_snapshot_id" is not null
          and "store_snapshot_hash" is not null
          and (
            ("provider" = 'apple' and "store_snapshot_at" is not null)
            or ("provider" = 'google' and "store_snapshot_at" is null)
          )
        )
      );`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "subscription_transaction_events" alter column "store_snapshot_at" set not null;`);

    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_store_snapshot_check";`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_store_snapshot_check" check (
        "lineage_id" is null
        or ("latest_transaction_id" is not null
          and "store_snapshot_at" is not null
          and "store_snapshot_id" is not null
          and "store_snapshot_hash" is not null)
      );`);
  }

}
