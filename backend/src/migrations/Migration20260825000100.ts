import { Migration } from '@mikro-orm/migrations';

/**
 * PERF-6 — add a (status, updated_at) index on subscriptions.
 *
 * Supports the subscription-expiry sweep's status filter + updatedAt ordering
 * (SubscriptionExpiryTask scans status IN (active, past_due, ...) and sorts by
 * updatedAt) so it does not full-scan the table as it grows.
 */
export class Migration20260825000100 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create index if not exists "subscriptions_status_updated_at_index" on "subscriptions" ("status", "updated_at");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index if exists "subscriptions_status_updated_at_index";`);
  }

}
