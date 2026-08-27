import { Migration } from '@mikro-orm/migrations';

export class Migration20260827034655 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create index "worker_failed_jobs_retried_at_index" on "worker_failed_jobs" ("retried_at");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index "worker_failed_jobs_retried_at_index";`);
  }

}
