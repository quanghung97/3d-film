// @ts-nocheck
import { jest } from '@jest/globals';
import { MODULE_METADATA } from '@nestjs/common/constants';

import { AppScheduleModule } from '@/scheduler.module';
import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionLineage } from '@/modules/payment/entities/subscription-lineage.entity';
import { SubscriptionGoogleTokenAlias } from '@/modules/payment/entities/subscription-google-token-alias.entity';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { StoreReconciliationTask } from '@/modules/payment/schedules/store-reconciliation.task';

function reconciliationMarkerDueClause(where: any): any {
  return where.$and?.find((condition) =>
    condition.$or?.some((branch) => 'lastStoreReconciledAt' in branch),
  );
}

function reconciliationMarkerDueBefore(where: any): Date | undefined {
  const markerClause = reconciliationMarkerDueClause(where);
  return markerClause?.$or?.find((branch) => branch.lastStoreReconciledAt?.$lt)
    ?.lastStoreReconciledAt.$lt;
}

function reconciliationSignalClause(where: any): any {
  return where.$and?.find((condition) =>
    condition.$or?.some(
      (branch) =>
        'storeSnapshotAt' in branch ||
        'pendingEffectiveAt' in branch ||
        'status' in branch,
    ),
  );
}

describe('StoreReconciliationTask', () => {
  it('registers the Store-refetch replacement instead of the local expiry task', () => {
    const providers = Reflect.getMetadata(
      MODULE_METADATA.PROVIDERS,
      AppScheduleModule,
    );

    expect(providers).toContain(StoreReconciliationTask);
    expect(providers.map((provider) => provider.name)).not.toContain(
      'SubscriptionExpiryTask',
    );
  });

  it('selects a bounded local candidate set but refetches and applies Store state through the shared command without local expiry mutations', async () => {
    const appleCandidate = {
      id: 'apple-subscription',
      lineageId: 'apple-lineage',
      storeSnapshotAt: new Date('2026-09-01T00:00:00.000Z'),
      pendingEffectiveAt: null,
      status: 'active',
    };
    const googleCandidate = {
      id: 'google-subscription',
      lineageId: 'google-lineage',
      provider: 'google',
      storeSnapshotAt: null,
      currentPeriodEnd: new Date('2027-09-01T00:00:00.000Z'),
      pendingEffectiveAt: null,
      status: 'billing_retry',
    };
    const execute = jest.fn().mockResolvedValue([
      {
        id: 'google-current-alias',
        lineageId: 'google-lineage',
        purchaseToken: 'verified-current-google-token',
      },
    ]);
    const em = {
      fork: jest.fn(),
      getConnection: jest.fn(() => ({ execute })),
      map: jest.fn((_entity, row) => row),
      find: jest.fn(async (entity) => {
        if (entity === Subscription) return [appleCandidate, googleCandidate];
        if (entity === SubscriptionLineage) {
          return [
            {
              id: 'apple-lineage',
              provider: 'apple',
              providerLineageKey: 'orig-tx-1',
            },
            {
              id: 'google-lineage',
              provider: 'google',
              providerLineageKey: 'google-lineage-key',
            },
          ];
        }
        if (entity === SubscriptionGoogleTokenAlias) {
          return [
            {
              lineageId: 'google-lineage',
              purchaseToken: 'verified-current-google-token',
              lastSeenAsCurrentAt: new Date('2026-09-12T00:00:00.000Z'),
            },
          ];
        }
        return [];
      }),
      nativeUpdate: jest.fn(),
      transactional: jest.fn(async (callback) => callback(em)),
      persist: jest.fn(),
      flush: jest.fn(),
    };
    em.fork.mockReturnValue(em);
    const appleAdapter = {
      refetchStoreSubscription: jest
        .fn()
        .mockResolvedValue({ provider: 'apple' }),
    };
    const googleAdapter = {
      refetchStoreSubscription: jest
        .fn()
        .mockResolvedValue({ provider: 'google' }),
    };
    const registry = {
      resolveStore: jest.fn((provider) =>
        provider === 'apple' ? appleAdapter : googleAdapter,
      ),
    };
    const storeClaim = {
      processStoreWebhook: jest
        .fn()
        .mockResolvedValue({ status: 'ignored_noop' }),
    };
    const logger = { info: jest.fn(), warn: jest.fn() };
    const task = new StoreReconciliationTask(logger, em, registry, storeClaim);

    await task.handleReconciliation();

    expect(em.find).toHaveBeenCalledWith(
      Subscription,
      expect.objectContaining({ lineageId: { $ne: null } }),
      expect.objectContaining({
        fields: expect.arrayContaining(['id', 'lineageId']),
        limit: 100,
        orderBy: expect.objectContaining({
          lastStoreReconciledAt: 'ASC NULLS FIRST',
        }),
      }),
    );
    const subscriptionQuery = em.find.mock.calls.find(
      ([entity]) => entity === Subscription,
    )[1];
    expect(reconciliationSignalClause(subscriptionQuery).$or).toEqual(
      expect.arrayContaining([{ provider: 'google' }]),
    );
    expect(googleCandidate.storeSnapshotAt).toBeNull();
    expect(googleCandidate.currentPeriodEnd).toEqual(
      new Date('2027-09-01T00:00:00.000Z'),
    );
    expect(storeClaim.processStoreWebhook).toHaveBeenCalledTimes(2);
    expect(storeClaim.processStoreWebhook).toHaveBeenCalledWith(
      'apple',
      expect.objectContaining({
        eventType: 'reconciliation',
        providerSubscriptionId: 'orig-tx-1',
      }),
      expect.any(Function),
    );
    expect(storeClaim.processStoreWebhook).toHaveBeenCalledWith(
      'google',
      expect.objectContaining({
        eventType: 'reconciliation',
        providerSubscriptionId: 'verified-current-google-token',
      }),
      expect.any(Function),
    );
    const appleRefetch = storeClaim.processStoreWebhook.mock.calls[0][2];
    const googleRefetch = storeClaim.processStoreWebhook.mock.calls[1][2];
    await expect(appleRefetch()).resolves.toEqual({ provider: 'apple' });
    await expect(googleRefetch()).resolves.toEqual({ provider: 'google' });
    expect(appleAdapter.refetchStoreSubscription).toHaveBeenCalledWith(
      'orig-tx-1',
    );
    expect(googleAdapter.refetchStoreSubscription).toHaveBeenCalledWith(
      'verified-current-google-token',
    );
    expect(execute).toHaveBeenCalledWith(
      expect.stringContaining('DISTINCT ON ("lineage_id")'),
      ['google-lineage'],
      'all',
    );
    expect(em.find).not.toHaveBeenCalledWith(
      SubscriptionGoogleTokenAlias,
      expect.anything(),
      expect.anything(),
    );
    expect(em.nativeUpdate).toHaveBeenCalledWith(
      Subscription,
      {
        id: 'apple-subscription',
        $or: [
          { lastStoreReconciledAt: null },
          { lastStoreReconciledAt: { $lt: expect.any(Date) } },
        ],
      },
      { lastStoreReconciledAt: expect.any(Date) },
    );
    expect(em.nativeUpdate).toHaveBeenCalledWith(
      Subscription,
      {
        id: 'google-subscription',
        $or: [
          { lastStoreReconciledAt: null },
          { lastStoreReconciledAt: { $lt: expect.any(Date) } },
        ],
      },
      { lastStoreReconciledAt: expect.any(Date) },
    );
    expect(em.transactional).toHaveBeenCalledTimes(2);
    expect(em.persist).not.toHaveBeenCalled();
    expect(em.flush).not.toHaveBeenCalled();
  });

  it('requires a due reconciliation marker so an all-no-op batch advances to the next candidate', async () => {
    jest.useFakeTimers();
    jest.setSystemTime(new Date('2026-09-13T01:23:45.000Z'));
    const candidates = Array.from({ length: 101 }, (_, index) => ({
      id: `subscription-${index + 1}`,
      lineageId: `lineage-${index + 1}`,
      storeSnapshotAt: new Date('2026-09-01T00:00:00.000Z'),
      lastStoreReconciledAt: null,
    }));
    const subscriptionQueries: any[] = [];
    const em = {
      fork: jest.fn(),
      find: jest.fn(async (entity, where) => {
        if (entity === Subscription) {
          subscriptionQueries.push(where);
          const markerDueBefore = reconciliationMarkerDueBefore(where);
          return candidates
            .filter(
              (candidate) =>
                !markerDueBefore ||
                candidate.lastStoreReconciledAt === null ||
                candidate.lastStoreReconciledAt < markerDueBefore,
            )
            .slice(0, 100);
        }
        if (entity === SubscriptionLineage) {
          return where.id.$in.map((id: string) => ({
            id,
            provider: 'apple',
            providerLineageKey: `original-transaction-${id.split('-')[1]}`,
          }));
        }
        return [];
      }),
      nativeUpdate: jest.fn(async (_entity, where, values) => {
        const candidate = candidates.find((item) => item.id === where.id);
        candidate.lastStoreReconciledAt = values.lastStoreReconciledAt;
      }),
      transactional: jest.fn(async (callback) => callback(em)),
    };
    em.fork.mockReturnValue(em);
    const adapter = {
      refetchStoreSubscription: jest
        .fn()
        .mockResolvedValue({ provider: 'apple' }),
    };
    const registry = { resolveStore: jest.fn(() => adapter) };
    const storeClaim = {
      processStoreWebhook: jest
        .fn()
        .mockResolvedValue({ status: 'ignored_noop' }),
    };
    const task = new StoreReconciliationTask(
      { info: jest.fn(), warn: jest.fn() },
      em,
      registry,
      storeClaim,
    );

    try {
      await task.handleReconciliation();
      await task.handleReconciliation();

      expect(subscriptionQueries).toHaveLength(2);
      for (const where of subscriptionQueries) {
        expect(where).toEqual(
          expect.objectContaining({ lineageId: { $ne: null } }),
        );
        expect(reconciliationMarkerDueClause(where)).toEqual({
          $or: [
            {
              lastStoreReconciledAt: {
                $lt: new Date('2026-09-13T00:00:00.000Z'),
              },
            },
            { lastStoreReconciledAt: null },
          ],
        });
        expect(reconciliationSignalClause(where)).toEqual({
          $or: [
            {
              storeSnapshotAt: {
                $lt: new Date('2026-09-12T19:23:45.000Z'),
              },
            },
            { storeSnapshotAt: null },
            { provider: 'google' },
            {
              pendingEffectiveAt: {
                $lte: new Date('2026-09-13T01:23:45.000Z'),
              },
            },
            {
              status: {
                $in: [
                  SubscriptionStatus.GRACE_PERIOD,
                  SubscriptionStatus.BILLING_RETRY,
                ],
              },
            },
          ],
        });
      }
      expect(storeClaim.processStoreWebhook).toHaveBeenCalledTimes(101);
      expect(storeClaim.processStoreWebhook.mock.calls[100][1]).toEqual(
        expect.objectContaining({
          providerSubscriptionId: 'original-transaction-101',
        }),
      );
      expect(em.nativeUpdate).toHaveBeenCalledTimes(101);
      expect(em.transactional).toHaveBeenCalledTimes(101);
      expect(
        candidates.filter((candidate) => candidate.lastStoreReconciledAt)
          .length,
      ).toBe(101);

      jest.setSystemTime(new Date('2026-09-13T07:23:45.000Z'));
      await task.handleReconciliation();

      expect(reconciliationMarkerDueClause(subscriptionQueries[2])).toEqual({
        $or: [
          {
            lastStoreReconciledAt: {
              $lt: new Date('2026-09-13T06:00:00.000Z'),
            },
          },
          { lastStoreReconciledAt: null },
        ],
      });
      expect(reconciliationSignalClause(subscriptionQueries[2])).toEqual({
        $or: [
          {
            storeSnapshotAt: {
              $lt: new Date('2026-09-13T01:23:45.000Z'),
            },
          },
          { storeSnapshotAt: null },
          { provider: 'google' },
          {
            pendingEffectiveAt: {
              $lte: new Date('2026-09-13T07:23:45.000Z'),
            },
          },
          {
            status: {
              $in: [
                SubscriptionStatus.GRACE_PERIOD,
                SubscriptionStatus.BILLING_RETRY,
              ],
            },
          },
        ],
      });
      expect(storeClaim.processStoreWebhook).toHaveBeenCalledTimes(201);
    } finally {
      jest.useRealTimers();
    }
  });

  it('keeps a failed Store reconciliation due for the next run', async () => {
    jest.useFakeTimers();
    jest.setSystemTime(new Date('2026-09-13T01:23:45.000Z'));
    const candidate = {
      id: 'apple-subscription',
      lineageId: 'apple-lineage',
      storeSnapshotAt: new Date('2026-09-01T00:00:00.000Z'),
      lastStoreReconciledAt: null,
    };
    const subscriptionQueries: any[] = [];
    const em = {
      fork: jest.fn(),
      find: jest.fn(async (entity, where) => {
        if (entity === Subscription) {
          subscriptionQueries.push(where);
          const markerDueBefore = reconciliationMarkerDueBefore(where);
          return !markerDueBefore ||
            candidate.lastStoreReconciledAt === null ||
            candidate.lastStoreReconciledAt < markerDueBefore
            ? [candidate]
            : [];
        }
        if (entity === SubscriptionLineage) {
          return [
            {
              id: 'apple-lineage',
              provider: 'apple',
              providerLineageKey: 'orig-tx-1',
            },
          ];
        }
        return [];
      }),
      nativeUpdate: jest.fn(),
      transactional: jest.fn(async (callback) => callback(em)),
    };
    em.fork.mockReturnValue(em);
    const logger = { info: jest.fn(), warn: jest.fn() };
    const storeClaim = {
      processStoreWebhook: jest
        .fn()
        .mockRejectedValueOnce(new Error('retryable'))
        .mockResolvedValueOnce({ status: 'ignored_noop' }),
    };
    const task = new StoreReconciliationTask(
      logger,
      em,
      {
        resolveStore: jest.fn(() => ({ refetchStoreSubscription: jest.fn() })),
      },
      storeClaim,
    );

    try {
      await task.handleReconciliation();

      expect(candidate.lastStoreReconciledAt).toBeNull();

      await task.handleReconciliation();

      expect(subscriptionQueries).toHaveLength(2);
      expect(subscriptionQueries.map(reconciliationMarkerDueBefore)).toEqual([
        new Date('2026-09-13T00:00:00.000Z'),
        new Date('2026-09-13T00:00:00.000Z'),
      ]);
      expect(storeClaim.processStoreWebhook).toHaveBeenCalledTimes(2);
      expect(em.transactional).toHaveBeenCalledTimes(1);
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        Subscription,
        {
          id: 'apple-subscription',
          $or: [
            { lastStoreReconciledAt: null },
            { lastStoreReconciledAt: { $lt: expect.any(Date) } },
          ],
        },
        { lastStoreReconciledAt: expect.any(Date) },
      );
      expect(logger.warn).toHaveBeenCalledWith(
        'Store reconciliation candidate failed',
      );
    } finally {
      jest.useRealTimers();
    }
  });

  it('only advances eligible completed outcomes and does not regress a newer overlapping marker', async () => {
    jest.useFakeTimers();
    const now = new Date('2026-09-13T01:23:45.000Z');
    jest.setSystemTime(now);
    const candidates = [
      {
        id: 'already-processed',
        lineageId: 'lineage-1',
        lastStoreReconciledAt: null,
      },
      {
        id: 'no-lineage',
        lineageId: 'lineage-2',
        lastStoreReconciledAt: null,
      },
      {
        id: 'overlapped',
        lineageId: 'lineage-3',
        lastStoreReconciledAt: null,
      },
    ];
    const em = {
      fork: jest.fn(),
      find: jest.fn(async (entity) => {
        if (entity === Subscription) return candidates;
        if (entity === SubscriptionLineage) {
          return candidates.map((candidate) => ({
            id: candidate.lineageId,
            provider: 'apple',
            providerLineageKey: `original-${candidate.id}`,
          }));
        }
        return [];
      }),
      nativeUpdate: jest.fn(async (_entity, where, values) => {
        const candidate = candidates.find((item) => item.id === where.id);
        if (candidate.id === 'overlapped') {
          candidate.lastStoreReconciledAt = new Date(now.getTime() + 60_000);
        }
        const isStillOlder =
          candidate.lastStoreReconciledAt === null ||
          candidate.lastStoreReconciledAt < values.lastStoreReconciledAt;
        if (isStillOlder) {
          candidate.lastStoreReconciledAt = values.lastStoreReconciledAt;
        }
      }),
      transactional: jest.fn(async (callback) => callback(em)),
    };
    em.fork.mockReturnValue(em);
    const storeClaim = {
      processStoreWebhook: jest
        .fn()
        .mockResolvedValueOnce({ status: 'already_processed' })
        .mockResolvedValueOnce({ status: 'ignored_no_lineage' })
        .mockResolvedValueOnce({ status: 'ignored_noop' }),
    };
    const task = new StoreReconciliationTask(
      { info: jest.fn(), warn: jest.fn() },
      em,
      {
        resolveStore: jest.fn(() => ({
          refetchStoreSubscription: jest.fn().mockResolvedValue({}),
        })),
      },
      storeClaim,
    );

    try {
      await task.handleReconciliation();

      expect(em.nativeUpdate).toHaveBeenCalledTimes(1);
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        Subscription,
        {
          id: 'overlapped',
          $or: [
            { lastStoreReconciledAt: null },
            { lastStoreReconciledAt: { $lt: now } },
          ],
        },
        { lastStoreReconciledAt: now },
      );
      expect(candidates[0].lastStoreReconciledAt).toBeNull();
      expect(candidates[1].lastStoreReconciledAt).toBeNull();
      expect(candidates[2].lastStoreReconciledAt).toEqual(
        new Date(now.getTime() + 60_000),
      );
    } finally {
      jest.useRealTimers();
    }
  });

  it('isolates a malformed Google alias and continues with later candidates without leaking details', async () => {
    const encryptedToken = 'malformed-encrypted-google-token';
    const candidates = [
      {
        id: 'bad-google-subscription',
        lineageId: 'bad-google-lineage',
        lastStoreReconciledAt: null,
      },
      {
        id: 'later-apple-subscription',
        lineageId: 'later-apple-lineage',
        lastStoreReconciledAt: null,
      },
    ];
    const execute = jest.fn().mockResolvedValue([
      {
        id: 'malformed-alias',
        lineageId: 'bad-google-lineage',
        purchaseToken: encryptedToken,
      },
    ]);
    const em = {
      fork: jest.fn(),
      getConnection: jest.fn(() => ({ execute })),
      map: jest.fn((_entity, row) => {
        if (row.id === 'malformed-alias') {
          throw new Error(`cannot decrypt ${encryptedToken}`);
        }
        return row;
      }),
      find: jest.fn(async (entity) => {
        if (entity === Subscription) return candidates;
        if (entity === SubscriptionLineage) {
          return [
            {
              id: 'bad-google-lineage',
              provider: 'google',
              providerLineageKey: 'bad-google-lineage-key',
            },
            {
              id: 'later-apple-lineage',
              provider: 'apple',
              providerLineageKey: 'later-apple-origin',
            },
          ];
        }
        return [];
      }),
      nativeUpdate: jest.fn(),
      transactional: jest.fn(async (callback) => callback(em)),
    };
    em.fork.mockReturnValue(em);
    const logger = { info: jest.fn(), warn: jest.fn() };
    const storeClaim = {
      processStoreWebhook: jest
        .fn()
        .mockResolvedValue({ status: 'ignored_noop' }),
    };
    const appleAdapter = {
      refetchStoreSubscription: jest
        .fn()
        .mockResolvedValue({ provider: 'apple' }),
    };
    const task = new StoreReconciliationTask(
      logger,
      em,
      {
        resolveStore: jest.fn((provider) => {
          if (provider === 'apple') return appleAdapter;
          return { refetchStoreSubscription: jest.fn() };
        }),
      },
      storeClaim,
    );

    await expect(task.handleReconciliation()).resolves.toBeUndefined();

    expect(execute).toHaveBeenCalledTimes(1);
    expect(execute.mock.calls[0][0]).toContain('DISTINCT ON ("lineage_id")');
    expect(storeClaim.processStoreWebhook).toHaveBeenCalledTimes(1);
    expect(storeClaim.processStoreWebhook).toHaveBeenCalledWith(
      'apple',
      expect.objectContaining({
        providerSubscriptionId: 'later-apple-origin',
      }),
      expect.any(Function),
    );
    expect(em.nativeUpdate).toHaveBeenCalledTimes(1);
    expect(em.nativeUpdate).toHaveBeenCalledWith(
      Subscription,
      expect.objectContaining({ id: 'later-apple-subscription' }),
      { lastStoreReconciledAt: expect.any(Date) },
    );
    expect(logger.warn).toHaveBeenCalledWith(
      'Store reconciliation candidate failed',
    );
    const loggedMessages = logger.warn.mock.calls.flat().join(' ');
    expect(loggedMessages).not.toContain(encryptedToken);
    expect(loggedMessages).not.toContain('bad-google-lineage');
    expect(candidates[0].lastStoreReconciledAt).toBeNull();
  });

  it('fetches only the latest current Google token from a long alias chain', async () => {
    const longAliasChain = Array.from({ length: 250 }, (_, index) => ({
      lineageId: 'google-lineage',
      purchaseToken: `historical-token-${index + 1}`,
    }));
    const execute = jest
      .fn()
      .mockResolvedValue([{ id: 'latest-alias', ...longAliasChain.at(-1) }]);
    const candidate = {
      id: 'google-subscription',
      lineageId: 'google-lineage',
    };
    const em = {
      fork: jest.fn(),
      getConnection: jest.fn(() => ({ execute })),
      map: jest.fn((_entity, row) => row),
      find: jest.fn(async (entity) => {
        if (entity === Subscription) return [candidate];
        if (entity === SubscriptionLineage) {
          return [
            {
              id: 'google-lineage',
              provider: 'google',
              providerLineageKey: 'google-lineage-key',
            },
          ];
        }
        if (entity === SubscriptionGoogleTokenAlias) {
          throw new Error('historical aliases must not be hydrated');
        }
        return [];
      }),
      nativeUpdate: jest.fn(),
      transactional: jest.fn(async (callback) => callback(em)),
    };
    em.fork.mockReturnValue(em);
    const adapter = { refetchStoreSubscription: jest.fn() };
    const registry = { resolveStore: jest.fn(() => adapter) };
    const storeClaim = {
      processStoreWebhook: jest
        .fn()
        .mockResolvedValue({ status: 'ignored_noop' }),
    };
    const task = new StoreReconciliationTask(
      { info: jest.fn(), warn: jest.fn() },
      em,
      registry,
      storeClaim,
    );

    await task.handleReconciliation();

    expect(execute).toHaveBeenCalledTimes(1);
    const [sql, params, mode] = execute.mock.calls[0];
    expect(sql).toContain('DISTINCT ON ("lineage_id")');
    expect(sql).toContain('"last_seen_as_current_at" DESC');
    expect(sql).toContain('"id" DESC');
    expect(params).toEqual(['google-lineage']);
    expect(mode).toBe('all');
    expect(storeClaim.processStoreWebhook).toHaveBeenCalledWith(
      'google',
      expect.objectContaining({
        providerSubscriptionId: 'historical-token-250',
      }),
      expect.any(Function),
    );
  });
});
