import { Migration } from '@mikro-orm/migrations';

/**
 * MED-PERF-1 / MED-PERF-5 / MED-PERF-7 — add missing indexes.
 *
 * - notification_settings (enabled, user_id, type): supports
 *   find(NotificationSetting, { enabled: true }, { orderBy: { userId, type } }).
 * - users (deleted_at): supports the global soft-delete filter (deleted_at IS NULL)
 *   on every User query and AccountAnonymizeTask's UPDATE WHERE deleted_at IS NOT NULL.
 * - subscriptions (status, current_period_end): supports SubscriptionExpiryTask's
 *   currentPeriodEnd filter and entitlement/getActiveSubscription orderBy.
 * - device_tokens (user_id, token): composite unique so a user can't register the
 *   same token twice (N3). Replaces the old single-column token unique.
 */
export class Migration20260824120000 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create index if not exists "notification_settings_enabled_user_id_type_index" on "notification_settings" ("enabled", "user_id", "type");`);
    this.addSql(`create index if not exists "users_deleted_at_index" on "users" ("deleted_at");`);
    this.addSql(`create index if not exists "subscriptions_status_current_period_end_index" on "subscriptions" ("status", "current_period_end");`);
    this.addSql(`alter table "device_tokens" drop constraint if exists "device_tokens_token_unique";`);
    this.addSql(`alter table "device_tokens" add constraint "device_tokens_user_id_token_unique" unique ("user_id", "token");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index if exists "notification_settings_enabled_user_id_type_index";`);
    this.addSql(`drop index if exists "users_deleted_at_index";`);
    this.addSql(`drop index if exists "subscriptions_status_current_period_end_index";`);
    this.addSql(`alter table "device_tokens" drop constraint if exists "device_tokens_user_id_token_unique";`);
    this.addSql(`alter table "device_tokens" add constraint "device_tokens_token_unique" unique ("token");`);
  }

}
