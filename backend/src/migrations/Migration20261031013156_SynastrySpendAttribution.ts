import { Migration } from '@mikro-orm/migrations';

export class Migration20261031013156_SynastrySpendAttribution extends Migration {

  override up(): void | Promise<void> {
    this.addSql(`alter table synastry_entitlement_balances add column last_renewal_period_start timestamptz null`);
    this.addSql(`alter table synastry_turns add column paid_lineage_id uuid null, add column refund_reconciliation_required boolean not null default false`);
    this.addSql(`create index synastry_turns_paid_lineage_id_index on synastry_turns (paid_lineage_id)`);
  }

  override down(): void | Promise<void> {
    this.addSql(`alter table synastry_entitlement_balances drop column last_renewal_period_start`);
    this.addSql(`drop index synastry_turns_paid_lineage_id_index`);
    this.addSql(`alter table synastry_turns drop column paid_lineage_id, drop column refund_reconciliation_required`);
  }

}
