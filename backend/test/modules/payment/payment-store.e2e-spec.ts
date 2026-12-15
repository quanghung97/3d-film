// @ts-nocheck
import { randomUUID } from 'crypto';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { Client } from 'pg';

const disposableDatabaseName = process.env.DATABASE_NAME;
const storeSchemaTestRequested =
  process.env.STORE_SCHEMA_TEST_DATABASE === 'true';
const execFileAsync = promisify(execFile);
const taskOneMigrationName = 'Migration20260912175230';
const taskTwoMigrationName = 'Migration20260912182319';
const taskThreeMigrationName = 'Migration20260913035839';
const providerAwareOrderingMigrationName = 'Migration20260913161727';

if (
  storeSchemaTestRequested &&
  !disposableDatabaseName?.startsWith('astara_store_schema_')
) {
  throw new Error(
    'STORE_SCHEMA_TEST_DATABASE=true requires DATABASE_NAME to start with "astara_store_schema_".',
  );
}

// This suite mutates schema data directly to prove PostgreSQL constraints. It is
// intentionally skipped unless the caller supplies the dedicated disposable DB.
const describeStoreDatabase = storeSchemaTestRequested
  ? describe
  : describe.skip;

describeStoreDatabase('Store subscription schema (e2e)', () => {
  let client: Client;
  let hasCanonicalTables = false;

  const ids = {
    lineages: new Set<string>(),
    subscriptions: new Set<string>(),
    aliases: new Set<string>(),
    ownershipEvents: new Set<string>(),
    transactionEvents: new Set<string>(),
    webhookEvents: new Set<string>(),
  };

  const addId = (collection: Set<string>, id = randomUUID()) => {
    collection.add(id);
    return id;
  };

  const createNormalizedState = (overrides: Record<string, unknown> = {}) => ({
    currentProductId: 'com.geniport.lifelight.monthly',
    billingPeriod: 'monthly',
    status: 'active',
    currentPeriodStart: '2026-09-13T00:00:00.000Z',
    currentPeriodEnd: '2026-10-13T00:00:00.000Z',
    autoRenewing: true,
    isEntitling: true,
    pendingProductId: null,
    pendingEffectiveAt: null,
    revokedAt: null,
    revocationReason: null,
    ...overrides,
  });

  const createLegacyNormalizedState = () => {
    const state = createNormalizedState();
    delete state.isEntitling;
    return state;
  };

  const runMigration = async (
    script: 'db:migration:up' | 'db:migration:down',
    args: string[] = [],
  ) =>
    execFileAsync(
      process.platform === 'win32' ? 'npm.cmd' : 'npm',
      ['run', script, ...(args.length ? ['--', ...args] : [])],
      {
        cwd: process.cwd(),
        env: process.env,
      },
    );

  const assertLatestMigration = async (name: string) => {
    const { rows } = await client.query(
      `select "name"
       from "mikro_orm_migrations"
       order by "id" desc
       limit 1`,
    );
    expect(rows).toEqual([{ name }]);
  };

  const insertLineage = async ({
    id = addId(ids.lineages),
    provider = 'apple',
    providerLineageKey = `lineage-${randomUUID()}`,
  } = {}) => {
    await client.query(
      `insert into "subscription_lineages" (
        "id", "created_at", "updated_at", "provider", "provider_lineage_key"
      ) values ($1, now(), now(), $2, $3)`,
      [id, provider, providerLineageKey],
    );
    return { id, provider, providerLineageKey };
  };

  const insertProjection = async ({
    id = addId(ids.subscriptions),
    lineage,
    provider = lineage?.provider ?? 'apple',
    status = 'active',
    currentProductId = 'com.geniport.lifelight.monthly',
    billingPeriod = 'monthly',
    pendingProductId = null,
    pendingEffectiveAt = null,
    latestTransactionId = `transaction-${id}`,
    storeSnapshotAt = new Date(),
    storeSnapshotId = `snapshot-${id}`,
    storeSnapshotHash = `a${id.replaceAll('-', '').slice(0, 63)}`,
    isEntitling = true,
    revokedAt = null,
    revocationReason = null,
    currentPeriodEnd = new Date(Date.now() + 86_400_000),
  }: {
    id?: string;
    lineage?: { id: string; provider: string };
    provider?: string;
    status?: string;
    currentProductId?: string | null;
    billingPeriod?: string | null;
    pendingProductId?: string | null;
    pendingEffectiveAt?: Date | null;
    latestTransactionId?: string | null;
    storeSnapshotAt?: Date | null;
    storeSnapshotId?: string | null;
    storeSnapshotHash?: string | null;
    isEntitling?: boolean | null;
    revokedAt?: Date | null;
    revocationReason?: string | null;
    currentPeriodEnd?: Date | null;
  }) => {
    await client.query(
      `insert into "subscriptions" (
        "id", "created_at", "updated_at", "user_id", "plan_id", "provider",
        "provider_subscription_id", "status", "current_period_start",
        "current_period_end", "auto_renewing", "lineage_id", "current_product_id",
        "billing_period", "pending_product_id", "pending_effective_at",
        "latest_transaction_id", "store_snapshot_at", "store_snapshot_id",
        "store_snapshot_hash", "is_entitling", "revoked_at", "revocation_reason"
      ) values (
        $1, now(), now(), $2, $3, $4, $5, $6, now(), $7, true, $8, $9,
        $10, $11, $12, $13, $14, $15, $16, $17, $18, $19
      )`,
      [
        id,
        `legacy-user-${id}`,
        `legacy-plan-${id}`,
        provider,
        `legacy-store-id-${id}`,
        status,
        currentPeriodEnd,
        lineage?.id ?? null,
        currentProductId,
        billingPeriod,
        pendingProductId,
        pendingEffectiveAt,
        latestTransactionId,
        storeSnapshotAt,
        storeSnapshotId,
        storeSnapshotHash,
        isEntitling,
        revokedAt,
        revocationReason,
      ],
    );
    return id;
  };

  const insertTaskOneCanonicalProjection = async ({
    id = addId(ids.subscriptions),
    lineage,
  }: {
    id?: string;
    lineage: { id: string; provider: string };
  }) => {
    await client.query(
      `insert into "subscriptions" (
        "id", "created_at", "updated_at", "user_id", "plan_id", "provider",
        "provider_subscription_id", "status", "current_period_start",
        "current_period_end", "auto_renewing", "lineage_id", "current_product_id",
        "billing_period", "pending_product_id", "pending_effective_at",
        "latest_transaction_id", "store_snapshot_at", "store_snapshot_id",
        "store_snapshot_hash", "revoked_at", "revocation_reason"
      ) values (
        $1, now(), now(), $2, $3, $4, $5, 'active', now(), now() + interval '30 days',
        true, $6, 'com.geniport.lifelight.monthly', 'monthly', null, null, $7, now(), $8,
        $9, null, null
      )`,
      [
        id,
        `legacy-user-${id}`,
        `legacy-plan-${id}`,
        lineage.provider,
        `legacy-store-id-${id}`,
        lineage.id,
        `transaction-${id}`,
        `snapshot-${id}`,
        `a${id.replaceAll('-', '').slice(0, 63)}`,
      ],
    );
    return id;
  };

  const insertAlias = async ({
    id = addId(ids.aliases),
    lineageId,
    hash = `a${randomUUID().replaceAll('-', '').slice(0, 63)}`,
  }: {
    id?: string;
    lineageId: string;
    hash?: string;
  }) => {
    await client.query(
      `insert into "subscription_google_token_aliases" (
        "id", "lineage_id", "purchase_token_hash", "purchase_token",
        "first_seen_at", "last_seen_at"
      ) values ($1, $2, $3, $4, now(), now())`,
      [id, lineageId, hash, `encrypted-token-${id}`],
    );
    return { id, hash };
  };

  const insertTransactionEvent = async ({
    id = addId(ids.transactionEvents),
    lineageId,
    hash = `a${randomUUID().replaceAll('-', '').slice(0, 63)}`,
    storeSnapshotAt = new Date(),
    normalizedState = createNormalizedState(),
  }: {
    id?: string;
    lineageId: string;
    hash?: string;
    storeSnapshotAt?: Date | null;
    normalizedState?: Record<string, unknown>;
  }) => {
    await client.query(
      `insert into "subscription_transaction_events" (
        "id", "lineage_id", "store_snapshot_hash", "store_snapshot_at",
        "store_snapshot_id", "event_type", "latest_transaction_id",
        "normalized_state", "applied_at"
      ) values ($1, $2, $3, $4, $5, 'purchase', $6, $7::jsonb, now())`,
      [
        id,
        lineageId,
        hash,
        storeSnapshotAt,
        `snapshot-${id}`,
        `transaction-${id}`,
        JSON.stringify(normalizedState),
      ],
    );
    return { id, hash };
  };

  const insertOwnershipEvent = async ({
    id = addId(ids.ownershipEvents),
    lineageId,
    fromUserId = null,
    toUserId = randomUUID(),
    eventType = 'initial_claim',
    storeSnapshotId = `snapshot-${id}`,
    storeSnapshotHash = `a${randomUUID().replaceAll('-', '').slice(0, 63)}`,
  }: {
    id?: string;
    lineageId: string;
    fromUserId?: string | null;
    toUserId?: string;
    eventType?: string;
    storeSnapshotId?: string;
    storeSnapshotHash?: string;
  }) => {
    await client.query(
      `insert into "subscription_ownership_events" (
        "id", "lineage_id", "from_user_id", "to_user_id", "event_type",
        "store_snapshot_id", "store_snapshot_hash", "occurred_at"
      ) values ($1, $2, $3, $4, $5, $6, $7, now())`,
      [
        id,
        lineageId,
        fromUserId,
        toUserId,
        eventType,
        storeSnapshotId,
        storeSnapshotHash,
      ],
    );
    return { id, storeSnapshotHash };
  };

  beforeAll(async () => {
    client = new Client({
      host: process.env.DATABASE_HOST ?? 'localhost',
      port: Number(process.env.DATABASE_PORT ?? 5432),
      user: process.env.DATABASE_USER ?? 'postgres',
      password: process.env.DATABASE_PASSWORD ?? 'postgres',
      database: disposableDatabaseName,
    });
    await client.connect();
    // This suite rolls back specific Store migrations. Initialize an empty
    // disposable database only through that boundary, even as newer migrations ship.
    await runMigration('db:migration:up', [
      '--to',
      providerAwareOrderingMigrationName,
    ]);
    await assertLatestMigration(providerAwareOrderingMigrationName);
    hasCanonicalTables = true;
  }, 120_000);

  const deleteTrackedRows = async () => {
    if (!hasCanonicalTables) return;

    await client.query(
      'delete from "webhook_events" where "id" = any($1::uuid[])',
      [[...ids.webhookEvents]],
    );
    await client.query(
      'delete from "subscription_transaction_events" where "id" = any($1::uuid[])',
      [[...ids.transactionEvents]],
    );
    await client.query(
      'delete from "subscription_ownership_events" where "id" = any($1::uuid[])',
      [[...ids.ownershipEvents]],
    );
    await client.query(
      'delete from "subscription_google_token_aliases" where "id" = any($1::uuid[])',
      [[...ids.aliases]],
    );
    await client.query(
      'delete from "subscriptions" where "id" = any($1::uuid[])',
      [[...ids.subscriptions]],
    );
    await client.query(
      'delete from "subscription_lineages" where "id" = any($1::uuid[])',
      [[...ids.lineages]],
    );

    for (const collection of Object.values(ids)) collection.clear();
  };

  afterEach(deleteTrackedRows);

  afterAll(async () => {
    await client.end();
  });

  it('rejects duplicate provider lineage identities and unsupported canonical providers', async () => {
    const lineage = await insertLineage();

    await expect(
      insertLineage({
        provider: lineage.provider,
        providerLineageKey: lineage.providerLineageKey,
      }),
    ).rejects.toThrow();
    await expect(insertLineage({ provider: 'stripe' })).rejects.toThrow();
  });

  it('enforces one projection and only the two canonical SKU-period mappings', async () => {
    const lineage = await insertLineage();
    await insertProjection({ lineage });

    await expect(insertProjection({ lineage })).rejects.toThrow();

    const invalidSkuLineage = await insertLineage();
    await expect(
      insertProjection({
        lineage: invalidSkuLineage,
        currentProductId: 'com.geniport.lifelight.annual',
        billingPeriod: 'monthly',
      }),
    ).rejects.toThrow();

    const nullPeriodLineage = await insertLineage();
    await expect(
      insertProjection({
        lineage: nullPeriodLineage,
        currentPeriodEnd: null,
      }),
    ).rejects.toThrow();
  });

  it('accepts the annual canonical SKU with its yearly billing period', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        currentProductId: 'com.geniport.lifelight.annual',
        billingPeriod: 'yearly',
      }),
    ).resolves.toBeDefined();
  });

  it('rejects a Store projection whose provider differs from its lineage', async () => {
    const lineage = await insertLineage({ provider: 'apple' });

    await expect(
      insertProjection({ lineage, provider: 'google' }),
    ).rejects.toThrow();
  });

  it('accepts an allowed pending Store SKU with its effective time', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        pendingProductId: 'com.geniport.lifelight.annual',
        pendingEffectiveAt: new Date(Date.now() + 86_400_000),
      }),
    ).resolves.toBeDefined();
  });

  it.each([
    'active',
    'grace_period',
    'billing_retry',
    'expired',
    'revoked',
    'superseded',
  ])('accepts canonical Store status %s', async (status) => {
    const lineage = await insertLineage();

    await expect(insertProjection({ lineage, status })).resolves.toBeDefined();
  });

  it('rejects the monthly canonical SKU with a yearly billing period', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        currentProductId: 'com.geniport.lifelight.monthly',
        billingPeriod: 'yearly',
      }),
    ).rejects.toThrow();
  });

  it('rejects a pending Store SKU without its effective time', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        pendingProductId: 'com.geniport.lifelight.monthly',
      }),
    ).rejects.toThrow();
  });

  it('rejects an unsupported pending Store SKU despite an effective time', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        pendingProductId: 'com.geniport.lifelight.weekly',
        pendingEffectiveAt: new Date(Date.now() + 86_400_000),
      }),
    ).rejects.toThrow();
  });

  it('rejects a canonical projection with neither current product nor billing period', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        currentProductId: null,
        billingPeriod: null,
      }),
    ).rejects.toThrow();
  });

  it('rejects a canonical projection with a current product but no billing period', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        currentProductId: 'com.geniport.lifelight.monthly',
        billingPeriod: null,
      }),
    ).rejects.toThrow();
  });

  it('rejects a canonical projection with no current product despite a billing period', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        currentProductId: null,
        billingPeriod: 'monthly',
      }),
    ).rejects.toThrow();
  });

  it('rejects a canonical projection without its latest transaction ID', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({ lineage, latestTransactionId: null }),
    ).rejects.toThrow();
  });

  it('requires a Store snapshot time for canonical Apple projections but accepts null for Google', async () => {
    const appleLineage = await insertLineage({ provider: 'apple' });
    const googleLineage = await insertLineage({ provider: 'google' });

    await expect(
      insertProjection({ lineage: appleLineage, storeSnapshotAt: null }),
    ).rejects.toThrow();
    await expect(
      insertProjection({ lineage: googleLineage, storeSnapshotAt: null }),
    ).resolves.toBeDefined();
  });

  it('rejects a canonical projection without its Store snapshot ID', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({ lineage, storeSnapshotId: null }),
    ).rejects.toThrow();
  });

  it('rejects a canonical projection without its Store snapshot hash', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({ lineage, storeSnapshotHash: null }),
    ).rejects.toThrow();
  });

  it('rejects a canonical projection with a retained legacy status', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({ lineage, status: 'trialing' }),
    ).rejects.toThrow();
  });

  it('rejects a canonical pending effective time without a pending product', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({
        lineage,
        pendingEffectiveAt: new Date(Date.now() + 86_400_000),
      }),
    ).rejects.toThrow();
  });

  it('continues to accept a legacy projection with a null entitling fact', async () => {
    await expect(
      insertProjection({
        currentProductId: null,
        billingPeriod: null,
        pendingProductId: null,
        pendingEffectiveAt: null,
        latestTransactionId: null,
        storeSnapshotAt: null,
        storeSnapshotId: null,
        storeSnapshotHash: null,
        isEntitling: null,
        revokedAt: null,
        revocationReason: null,
      }),
    ).resolves.toBeDefined();
  });

  it('rejects a canonical projection with a null entitling fact', async () => {
    const lineage = await insertLineage();

    await expect(
      insertProjection({ lineage, isEntitling: null }),
    ).rejects.toThrow();
  });

  it('keeps one global Google token alias and appends one ledger event per snapshot hash', async () => {
    const lineage = await insertLineage({ provider: 'google' });
    const alias = await insertAlias({ lineageId: lineage.id });

    await expect(
      insertTransactionEvent({ lineageId: lineage.id, storeSnapshotAt: null }),
    ).resolves.toEqual(expect.objectContaining({ id: expect.any(String) }));

    await expect(
      insertAlias({ lineageId: lineage.id, hash: alias.hash }),
    ).rejects.toThrow();

    const first = await insertTransactionEvent({ lineageId: lineage.id });
    await expect(
      insertTransactionEvent({ lineageId: lineage.id, hash: first.hash }),
    ).rejects.toThrow();

    await insertTransactionEvent({ lineageId: lineage.id });
    const { rows } = await client.query(
      'select count(*)::int as count from "subscription_transaction_events" where "lineage_id" = $1',
      [lineage.id],
    );
    expect(rows[0].count).toBe(3);
  });

  it('accepts the safe boolean entitling fact in normalized Store state', async () => {
    const lineage = await insertLineage();

    await expect(
      insertTransactionEvent({
        lineageId: lineage.id,
        normalizedState: createNormalizedState({ isEntitling: false }),
      }),
    ).resolves.toBeDefined();
  });

  it.each(['jws', 'purchaseToken', 'rawReceipt', 'webhookBody'])(
    'rejects proof-bearing normalized ledger field %s',
    async (proofField) => {
      const lineage = await insertLineage();

      await expect(
        insertTransactionEvent({
          lineageId: lineage.id,
          normalizedState: createNormalizedState({
            [proofField]: 'opaque-provider-proof',
          }),
        }),
      ).rejects.toThrow();
    },
  );

  it('rejects a normalized Store state that omits an approved key', async () => {
    const lineage = await insertLineage();
    const normalizedState = createNormalizedState();
    delete normalizedState.revocationReason;

    await expect(
      insertTransactionEvent({
        lineageId: lineage.id,
        normalizedState,
      }),
    ).rejects.toThrow();
  });

  it('rejects a normalized Store state with a non-boolean auto-renewing value', async () => {
    const lineage = await insertLineage();

    await expect(
      insertTransactionEvent({
        lineageId: lineage.id,
        normalizedState: createNormalizedState({ autoRenewing: 'true' }),
      }),
    ).rejects.toThrow();
  });

  it('rejects invalid ownership-event type and user combinations', async () => {
    const lineage = await insertLineage();

    await expect(
      insertOwnershipEvent({
        lineageId: lineage.id,
        fromUserId: randomUUID(),
      }),
    ).rejects.toThrow();
    await expect(
      insertOwnershipEvent({
        lineageId: lineage.id,
        eventType: 'ownership_transfer',
      }),
    ).rejects.toThrow();
    const userId = randomUUID();
    await expect(
      insertOwnershipEvent({
        lineageId: lineage.id,
        eventType: 'ownership_transfer',
        fromUserId: userId,
        toUserId: userId,
      }),
    ).rejects.toThrow();
  });

  it('rejects an otherwise-valid ownership event without a matching lineage', async () => {
    await expect(
      insertOwnershipEvent({ lineageId: randomUUID() }),
    ).rejects.toThrow();
  });

  it('has no receipt, JWS, purchase-token, or webhook-body ledger columns', async () => {
    const { rows } = await client.query(
      `select "column_name"
       from "information_schema"."columns"
       where "table_schema" = 'public'
         and "table_name" = 'subscription_transaction_events'`,
    );
    const columns = rows.map((row) => row.column_name);

    expect(columns).toEqual(
      expect.arrayContaining([
        'lineage_id',
        'store_snapshot_hash',
        'normalized_state',
      ]),
    );
    expect(columns).toEqual(
      expect.not.arrayContaining([
        'raw_receipt',
        'receipt',
        'jws',
        'purchase_token',
        'linked_purchase_token',
        'webhook_body',
      ]),
    );
  });

  it('applies provider-aware snapshot-time constraints with the corrective ordering migration', async () => {
    await assertLatestMigration(providerAwareOrderingMigrationName);
    const { rows: ledgerColumns } = await client.query(
      `select "is_nullable"
       from "information_schema"."columns"
       where "table_schema" = 'public'
         and "table_name" = 'subscription_transaction_events'
         and "column_name" = 'store_snapshot_at'`,
    );
    expect(ledgerColumns).toEqual([{ is_nullable: 'YES' }]);
  });

  it('adds and removes the nullable reconciliation marker and its due index with Task 3', async () => {
    let providerAwareOrderingWasReverted = false;
    let taskThreeWasReverted = false;
    try {
      await assertLatestMigration(providerAwareOrderingMigrationName);
      const { rows: initialColumns } = await client.query(
        `select "is_nullable"
         from "information_schema"."columns"
         where "table_schema" = 'public'
           and "table_name" = 'subscriptions'
           and "column_name" = 'last_store_reconciled_at'`,
      );
      expect(initialColumns).toEqual([{ is_nullable: 'YES' }]);
      const { rows: initialIndexes } = await client.query(
        `select "indexname", "indexdef"
         from "pg_indexes"
         where "schemaname" = 'public'
           and "tablename" = 'subscriptions'
           and "indexname" = 'subscriptions_reconciliation_due_index'`,
      );
      expect(initialIndexes).toEqual([
        expect.objectContaining({
          indexname: 'subscriptions_reconciliation_due_index',
          indexdef: expect.stringContaining('(last_store_reconciled_at, id)'),
        }),
      ]);

      await runMigration('db:migration:down');
      providerAwareOrderingWasReverted = true;
      await assertLatestMigration(taskThreeMigrationName);
      await runMigration('db:migration:down');
      taskThreeWasReverted = true;
      const { rows: revertedColumns } = await client.query(
        `select "column_name"
         from "information_schema"."columns"
         where "table_schema" = 'public'
           and "table_name" = 'subscriptions'
           and "column_name" = 'last_store_reconciled_at'`,
      );
      expect(revertedColumns).toHaveLength(0);
      const { rows: revertedIndexes } = await client.query(
        `select "indexname"
         from "pg_indexes"
         where "schemaname" = 'public'
           and "tablename" = 'subscriptions'
           and "indexname" = 'subscriptions_reconciliation_due_index'`,
      );
      expect(revertedIndexes).toHaveLength(0);

      await runMigration('db:migration:up', ['--to', taskThreeMigrationName]);
      await assertLatestMigration(taskThreeMigrationName);
      await runMigration('db:migration:up', [
        '--to',
        providerAwareOrderingMigrationName,
      ]);
      providerAwareOrderingWasReverted = false;
      taskThreeWasReverted = false;
      await assertLatestMigration(providerAwareOrderingMigrationName);
    } finally {
      if (taskThreeWasReverted) {
        await runMigration('db:migration:up', ['--to', taskThreeMigrationName]);
      }
      if (providerAwareOrderingWasReverted)
        await runMigration('db:migration:up', [
          '--to',
          providerAwareOrderingMigrationName,
        ]);
    }
  }, 120_000);

  it('preserves pre-Task-2 ledger rows on up and removes isEntitling before down restores the old shape', async () => {
    let taskTwoWasReverted = false;
    let taskThreeWasReverted = false;
    let providerAwareOrderingWasReverted = false;
    try {
      await assertLatestMigration(providerAwareOrderingMigrationName);
      await runMigration('db:migration:down');
      providerAwareOrderingWasReverted = true;
      await assertLatestMigration(taskThreeMigrationName);
      await runMigration('db:migration:down');
      taskThreeWasReverted = true;
      await assertLatestMigration(taskTwoMigrationName);
      await runMigration('db:migration:down');
      taskTwoWasReverted = true;
      await assertLatestMigration(taskOneMigrationName);
      const legacyLineage = await insertLineage();
      const taskOneProjection = await insertTaskOneCanonicalProjection({
        lineage: legacyLineage,
      });
      const legacyEvent = await insertTransactionEvent({
        lineageId: legacyLineage.id,
        normalizedState: createLegacyNormalizedState(),
      });

      await runMigration('db:migration:up', ['--to', taskTwoMigrationName]);
      await assertLatestMigration(taskTwoMigrationName);

      const { rows: afterUp } = await client.query(
        `select e."normalized_state", c."convalidated"
         from "subscription_transaction_events" e
         join "pg_constraint" c
           on c."conname" = 'subscription_transaction_events_normalized_state_shape_check'
         where e."id" = $1`,
        [legacyEvent.id],
      );
      expect(afterUp).toHaveLength(1);
      expect(afterUp[0].normalized_state).not.toHaveProperty('isEntitling');
      expect(afterUp[0].convalidated).toBe(false);
      const { rows: projectionAfterUp } = await client.query(
        `select s."is_entitling", c."convalidated"
         from "subscriptions" s
         join "pg_constraint" c
           on c."conname" = 'subscriptions_canonical_entitling_check'
         where s."id" = $1`,
        [taskOneProjection],
      );
      expect(projectionAfterUp).toEqual([
        expect.objectContaining({ is_entitling: null, convalidated: false }),
      ]);

      const canonicalLineage = await insertLineage();
      await expect(
        insertTransactionEvent({
          lineageId: canonicalLineage.id,
          normalizedState: createLegacyNormalizedState(),
        }),
      ).rejects.toThrow();
      const canonicalEvent = await insertTransactionEvent({
        lineageId: canonicalLineage.id,
      });

      await runMigration('db:migration:down');
      await assertLatestMigration(taskOneMigrationName);

      const { rows: afterDown } = await client.query(
        `select "normalized_state"
         from "subscription_transaction_events"
         where "id" = any($1::uuid[])`,
        [[legacyEvent.id, canonicalEvent.id]],
      );
      expect(afterDown).toHaveLength(2);
      for (const { normalized_state } of afterDown) {
        expect(normalized_state).not.toHaveProperty('isEntitling');
      }
      await expect(
        insertTransactionEvent({
          lineageId: canonicalLineage.id,
          normalizedState: createNormalizedState(),
        }),
      ).rejects.toThrow();
      const { rows: columns } = await client.query(
        `select "column_name"
         from "information_schema"."columns"
         where "table_schema" = 'public'
           and "table_name" = 'subscriptions'
           and "column_name" = 'is_entitling'`,
      );
      expect(columns).toHaveLength(0);
    } finally {
      if (taskTwoWasReverted) {
        try {
          await deleteTrackedRows();
        } finally {
          await runMigration('db:migration:up', [
            '--to',
            taskThreeMigrationName,
          ]);
          taskThreeWasReverted = false;
          await runMigration('db:migration:up', [
            '--to',
            providerAwareOrderingMigrationName,
          ]);
          providerAwareOrderingWasReverted = false;
          await assertLatestMigration(providerAwareOrderingMigrationName);
        }
      } else {
        if (taskThreeWasReverted) {
          await runMigration('db:migration:up', [
            '--to',
            taskThreeMigrationName,
          ]);
          taskThreeWasReverted = false;
        }
        if (providerAwareOrderingWasReverted) {
          await runMigration('db:migration:up', [
            '--to',
            providerAwareOrderingMigrationName,
          ]);
          providerAwareOrderingWasReverted = false;
        }
        await assertLatestMigration(providerAwareOrderingMigrationName);
      }
    }
    // Drives the migrator through eight `npm run` invocations; each ts-node boot
    // costs ~5s, so the default 30s budget expires before the assertions run.
  }, 120_000);
});
