import { Migration } from '@mikro-orm/migrations';

/**
 * Seeds the two Pro plan rows PlanService.mapProductToPlan() needs to resolve
 * a Store product ID to a plan — without a row here, every /payments/verify
 * call 404s with PAY-005 regardless of how correct the purchase itself is.
 *
 * price_monthly/price_yearly are PLACEHOLDER values (smallest currency unit,
 * e.g. cents) — replace with the real catalog price in a follow-up migration
 * or admin update once known; they do not affect purchase verification.
 */
export class Migration20260920041835_seed_default_plans extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`
      insert into "plans" ("id", "created_at", "updated_at", "name", "slug", "price_monthly", "price_yearly", "features", "sort_order", "product_refs")
      values
        (gen_random_uuid(), now(), now(), 'Monthly', 'monthly', 999, 9900, '{"core": true}', 1,
         '{"apple": ["com.geniport.lifelight.monthly"], "google": ["com.geniport.lifelight.monthly"]}'),
        (gen_random_uuid(), now(), now(), 'Yearly', 'yearly', 9900, 9900, '{"core": true, "save": true}', 2,
         '{"apple": ["com.geniport.lifelight.annual"], "google": ["com.geniport.lifelight.annual"]}')
      on conflict ("slug") do nothing;
    `);
  }

  override down(): void | Promise<void> {
    this.addSql(`delete from "plans" where "slug" in ('monthly', 'yearly');`);
  }

}
