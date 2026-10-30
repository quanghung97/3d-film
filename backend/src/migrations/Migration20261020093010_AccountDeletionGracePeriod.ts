import { Migration } from '@mikro-orm/migrations';

export class Migration20261020093010_AccountDeletionGracePeriod extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table "account_deletion_requests" add column "restore_until" timestamptz null;`);
    this.addSql(`alter table "account_deletion_requests" drop constraint "account_deletion_requests_state_check";`);
    this.addSql(`alter table "account_deletion_requests" add constraint "account_deletion_requests_state_check" check ("state" in ('pending', 'cancelled', 'purging', 'residue_failed', 'purged', 'failed'));`);
    this.addSql(`create index "account_deletion_requests_state_restore_until_index" on "account_deletion_requests" ("state", "restore_until");`);
  }

  override down(): void | Promise<void> {
    this.addSql(`do $$ begin
      if exists (select 1 from "account_deletion_requests" where "restore_until" is not null and "user_id" is not null and "state" not in ('cancelled', 'purged')) then
        raise exception 'Cannot remove recovery deadlines while recoverable account deletions exist';
      end if;
    end $$;`);
    this.addSql(`drop index "account_deletion_requests_state_restore_until_index";`);
    this.addSql(`alter table "account_deletion_requests" drop constraint "account_deletion_requests_state_check";`);
    this.addSql(`update "account_deletion_requests" set "state" = 'purged' where "state" = 'cancelled';`);
    this.addSql(`alter table "account_deletion_requests" add constraint "account_deletion_requests_state_check" check ("state" in ('pending', 'purging', 'residue_failed', 'purged', 'failed'));`);
    this.addSql(`alter table "account_deletion_requests" drop column "restore_until";`);
  }

}
