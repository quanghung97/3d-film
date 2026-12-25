import { Migration } from '@mikro-orm/migrations';

export class Migration20261225022932_SchedulerLoadControl extends Migration {
  override isTransactional(): boolean {
    return false; // Build lookup indexes concurrently on populated tables.
  }

  override up(): void {
    this.addSql(`alter table "users" add column if not exists "notification_plan_wakeup_at" timestamptz null;`);
    this.addSql(`alter table "calendar_month_caches" add column if not exists "refresh_lease_token" uuid null, add column if not exists "refresh_lease_until" timestamptz null;`);
    this.addSql(`create index concurrently if not exists "users_notification_plan_lease_until_index" on "users" ("notification_plan_lease_until") where "notification_plan_lease_token" is not null and "deleted_at" is null and "deletion_state" = 'active';`);
    this.addSql(`create index concurrently if not exists "users_timezone_id_active_index" on "users" ("timezone", "id") where "deleted_at" is null and "deletion_state" = 'active';`);
    this.addSql(`create index concurrently if not exists "calendar_month_caches_refresh_lease_until_index" on "calendar_month_caches" ("refresh_lease_until") where "refresh_lease_until" is not null;`);
  }

  override down(): void {
    this.addSql(`drop index concurrently if exists "calendar_month_caches_refresh_lease_until_index";`);
    this.addSql(`drop index concurrently if exists "users_notification_plan_lease_until_index";`);
    this.addSql(`drop index concurrently if exists "users_timezone_id_active_index";`);
    this.addSql(`alter table "calendar_month_caches" drop column if exists "refresh_lease_token", drop column if exists "refresh_lease_until";`);
    this.addSql(`alter table "users" drop column if exists "notification_plan_wakeup_at";`);
  }
}
