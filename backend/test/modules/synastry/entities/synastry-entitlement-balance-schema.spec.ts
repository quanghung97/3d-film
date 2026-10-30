// @ts-nocheck
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

import { synastryEntitlementBalanceSchema } from '@/modules/synastry/entities/synastry-entitlement-balance.entity';
import { synastryWalletSchema } from '@/modules/synastry/entities/synastry-wallet.entity';
import { synastryTurnSchema } from '@/modules/synastry/entities/synastry-turn.entity';

const getCheckExpression = (schema: any, name: string) =>
  schema.meta.checks.find((check: any) => check.name === name)?.expression;

describe('SynastryEntitlementBalance EntitySchema metadata', () => {
  it('keys the balance to the lineage as an identifying FK (PK = FK), ON DELETE RESTRICT', () => {
    expect(synastryEntitlementBalanceSchema.meta.tableName).toBe(
      'synastry_entitlement_balances',
    );
    const lineageId =
      synastryEntitlementBalanceSchema.meta.properties.lineageId;
    expect(lineageId.primary).toBe(true);
    expect(lineageId.kind).toBe('m:1');
    expect(lineageId.mapToPk).toBe(true);
    expect(lineageId.deleteRule).toBe('restrict');
    expect(lineageId.foreignKeyName).toBe(
      'synastry_entitlement_balances_lineage_id_foreign',
    );
  });

  it('defaults grants/consumption to zero and leaves grant/top-up markers nullable', () => {
    const properties = synastryEntitlementBalanceSchema.meta.properties;
    expect(properties.paidTurnsGranted.default).toBe(0);
    expect(properties.paidTurnsConsumed.default).toBe(0);
    expect(properties.initialGrantAt.nullable).toBe(true);
    expect(properties.lastTopupAt.nullable).toBe(true);
  });

  it('the CHECK constraint rejects paid_turns_consumed > paid_turns_granted', () => {
    const expression = getCheckExpression(
      synastryEntitlementBalanceSchema,
      'synastry_entitlement_balances_consumed_check',
    );
    expect(expression).toContain('"paid_turns_consumed" >= 0');
    expect(expression).toContain('"paid_turns_granted" >= 0');
    expect(expression).toContain(
      '"paid_turns_consumed" <= "paid_turns_granted"',
    );
  });
});

describe('SynastryWallet EntitySchema metadata (C2 — free-only after the split)', () => {
  it('keeps only user-scoped state: free_turns_remaining, profiles_used, content_locked', () => {
    const properties = synastryWalletSchema.meta.properties;
    expect(Object.keys(properties)).toEqual(
      expect.arrayContaining([
        'freeTurnsRemaining',
        'profilesUsed',
        'contentLocked',
      ]),
    );
    expect(properties.freeTurnsRemaining.fieldName).toBe(
      'free_turns_remaining',
    );
    // last_topup_at moved to the entitlement balance — no longer on the wallet.
    expect(properties.lastTopupAt).toBeUndefined();
  });
});

describe('SynastryTurn EntitySchema metadata (C2 — bucket-aware refunds)', () => {
  it('records which bucket a spend drew from, defaulting to the free bucket', () => {
    const properties = synastryTurnSchema.meta.properties;
    expect(properties.paidTurn.type).toBe('boolean');
    expect(properties.paidTurn.default).toBe(false);
    expect(properties.paidTurn.fieldName).toBe('paid_turn');
  });
});

describe('Migration20260929051945 rollback arithmetic', () => {
  // Regression guard: `down()` once added back `paid_turns_granted`, which
  // re-credited every paid turn spent since `up()` ran — rolling back after
  // 3 of 4 paid turns were used handed the wallet 5 turns instead of 2.
  // The legacy `turns_remaining` column means "still available", so the
  // remainder (granted - consumed) is the only correct value to restore.
  it('restores the paid REMAINDER, never the gross grant', () => {
    const source = readFileSync(
      join(process.cwd(), 'src/migrations/Migration20260929051945.ts'),
      'utf8',
    );
    const down = source.slice(source.indexOf('override down()'));

    expect(down).toContain('"paid_turns_granted" - seb."paid_turns_consumed"');
    expect(down).toContain('greatest(');
    // The bare gross-grant restore must not reappear.
    expect(down).not.toMatch(
      /free_turns_remaining"\s*\+\s*coalesce\(\s*seb\."paid_turns_granted",\s*0\)/,
    );
  });
});
