import { Migration } from '@mikro-orm/migrations';

export class Migration20261027090552 extends Migration {
  override up(): void {
    this.renameProducts('lifelight', 'astara');
  }

  override down(): void {
    this.renameProducts('astara', 'lifelight');
  }

  private renameProducts(from: string, to: string): void {
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_store_product_period_check";`);
    this.addSql(`alter table "subscriptions" drop constraint "subscriptions_pending_product_effective_at_check";`);
    for (const column of ['product_ref', 'current_product_id', 'pending_product_id']) {
      this.addSql(`update "subscriptions" set "${column}" = replace("${column}", 'com.geniport.${from}.', 'com.geniport.${to}.') where "${column}" like 'com.geniport.${from}.%';`);
    }
    this.addSql(`update "plans" set "product_refs" = replace("product_refs"::text, 'com.geniport.${from}.', 'com.geniport.${to}.')::jsonb where "product_refs"::text like '%com.geniport.${from}.%';`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_store_product_period_check" check (
      "lineage_id" is null or (
        "current_product_id" is not null and "billing_period" is not null and (
          ("current_product_id" = 'com.geniport.${to}.monthly' and "billing_period" = 'monthly') or
          ("current_product_id" = 'com.geniport.${to}.annual' and "billing_period" = 'yearly')
        )
      )
    );`);
    this.addSql(`alter table "subscriptions" add constraint "subscriptions_pending_product_effective_at_check" check (
      "lineage_id" is null or ("pending_product_id" is null and "pending_effective_at" is null) or (
        "pending_product_id" is not null and "pending_effective_at" is not null and
        "pending_product_id" in ('com.geniport.${to}.monthly', 'com.geniport.${to}.annual')
      )
    );`);
  }
}
