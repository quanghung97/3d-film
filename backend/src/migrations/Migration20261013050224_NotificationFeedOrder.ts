import { Migration } from '@mikro-orm/migrations';

export class Migration20261013050224_NotificationFeedOrder extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`create index "notifications_user_id_status_sent_at_created_at_id_index" on "notifications" ("user_id", "status", "sent_at" desc nulls last, "created_at" desc, "id" asc);`);
  }

  override down(): void | Promise<void> {
    this.addSql(`drop index "notifications_user_id_status_sent_at_created_at_id_index";`);
  }


}
