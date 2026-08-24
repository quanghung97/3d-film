import { Migration } from '@mikro-orm/migrations';

/**
 * SEC-3 — add the `role` column to `users`.
 *
 * Value set: 'user' (normal) and 'admin'. Default 'user' so existing rows stay
 * normal users; NOT NULL keeps the column authoritative. The User entity maps
 * `role` as a varchar (UserRole enum), default UserRole.USER.
 */
export class Migration20260825000000 extends Migration {

  override up(): void | Promise<void> {
    this.addSql(
      `alter table "users" add column "role" varchar(255) not null default 'user';`,
    );
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table "users" drop column "role";`);
  }

}
