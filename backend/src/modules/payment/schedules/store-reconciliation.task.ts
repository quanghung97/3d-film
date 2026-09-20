import { Injectable } from '@nestjs/common';
import { QueryOrder } from '@mikro-orm/core';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import {
  PaymentProvider,
  StorePaymentProvider,
  SubscriptionStatus,
} from '../enums';
import { PaymentGatewayRegistry } from '../adapters/payment-gateway.registry';
import { Subscription } from '../entities/subscription.entity';
import { SubscriptionLineage } from '../entities/subscription-lineage.entity';
import { SubscriptionGoogleTokenAlias } from '../entities/subscription-google-token-alias.entity';
import { StoreClaimService } from '../services/store-claim.service';

const RECONCILIATION_INTERVAL_MS = 6 * 60 * 60 * 1000;
const RECONCILIATION_BATCH_SIZE = 100;

/**
 * Safety-net refetch for canonical Store projections. Local data decides only
 * which bounded set to inspect; the Store snapshot remains the sole authority
 * for every lifecycle transition.
 */
@Injectable()
export class StoreReconciliationTask {
  constructor(
    @InjectPinoLogger(StoreReconciliationTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly registry: PaymentGatewayRegistry,
    private readonly storeClaimService: StoreClaimService,
  ) {}

  @Cron('0 */6 * * *')
  async handleReconciliation(): Promise<void> {
    const em = this.em.fork();
    const now = new Date();
    const staleBefore = new Date(now.getTime() - RECONCILIATION_INTERVAL_MS);
    const currentBucketStart = new Date(
      Math.floor(now.getTime() / RECONCILIATION_INTERVAL_MS) *
        RECONCILIATION_INTERVAL_MS,
    );
    const candidates = await em.find(
      Subscription,
      {
        lineageId: { $ne: null },
        $and: [
          {
            $or: [
              { lastStoreReconciledAt: { $lt: currentBucketStart } },
              { lastStoreReconciledAt: null },
            ],
          },
          {
            $or: [
              { storeSnapshotAt: { $lt: staleBefore } },
              { storeSnapshotAt: null },
              // Google V2 has no ordered update timestamp. Every due Google
              // projection is a Store-refetch candidate, even with a future
              // entitlement period end.
              {
                provider:
                  StorePaymentProvider.GOOGLE as unknown as PaymentProvider,
              },
              { pendingEffectiveAt: { $lte: now } },
              {
                status: {
                  $in: [
                    SubscriptionStatus.GRACE_PERIOD,
                    SubscriptionStatus.BILLING_RETRY,
                  ],
                },
              },
            ],
          },
        ],
      },
      {
        fields: ['id', 'lineageId'],
        limit: RECONCILIATION_BATCH_SIZE,
        orderBy: {
          lastStoreReconciledAt: QueryOrder.ASC_NULLS_FIRST,
          storeSnapshotAt: QueryOrder.ASC_NULLS_FIRST,
          id: QueryOrder.ASC,
        },
      },
    );
    const lineageIds = [
      ...new Set(
        candidates
          .map((candidate) => this.lineageId(candidate.lineageId))
          .filter((id): id is string => Boolean(id)),
      ),
    ];
    if (lineageIds.length === 0) return;

    const lineages = await em.find(
      SubscriptionLineage,
      { id: { $in: lineageIds } },
      { fields: ['id', 'provider', 'providerLineageKey'] },
    );
    const lineagesById = new Map(
      lineages.map((lineage) => [lineage.id, lineage]),
    );
    const googleLineageIds = lineages
      .filter((lineage) => lineage.provider === StorePaymentProvider.GOOGLE)
      .map((lineage) => lineage.id);
    // REASON: MikroORM cannot express one latest alias per lineage; DISTINCT ON
    // bounds token decryption to one selected alias per lineage.
    const googleAliases = googleLineageIds.length
      ? await em
          .getConnection()
          .execute<
            Array<{ id: string; lineageId: string; purchaseToken: string }>
          >(
            `SELECT DISTINCT ON ("lineage_id")
             "id",
             "lineage_id" AS "lineageId",
             "purchase_token" AS "purchaseToken"
           FROM "subscription_google_token_aliases"
           WHERE "lineage_id" IN (?)
             AND "last_seen_as_current_at" IS NOT NULL
           ORDER BY "lineage_id", "last_seen_as_current_at" DESC, "id" DESC`,
            googleLineageIds,
            'all',
          )
      : [];
    const currentGoogleAliasByLineage = new Map(
      googleAliases.map((alias) => [alias.lineageId, alias]),
    );

    for (const candidate of candidates) {
      const lineageId = this.lineageId(candidate.lineageId);
      if (!lineageId) continue;
      const lineage = lineagesById.get(lineageId);
      if (!lineage) continue;

      try {
        const provider = this.storeProvider(lineage.provider);
        if (!provider) continue;
        let providerReference = lineage.providerLineageKey;
        if (provider === StorePaymentProvider.GOOGLE) {
          const row = currentGoogleAliasByLineage.get(lineage.id);
          if (!row) continue;
          // Decryption happens only for this candidate so one malformed alias
          // cannot abort the bounded batch.
          const alias = em.map(SubscriptionGoogleTokenAlias, row, {
            mapped: true,
          });
          if (
            this.lineageId(alias.lineageId) !== lineage.id ||
            !alias.purchaseToken
          ) {
            throw new Error('invalid Google reconciliation alias');
          }
          providerReference = alias.purchaseToken;
        }
        if (!providerReference) continue;

        const adapter = this.registry.resolveStore(provider);
        const refetch = adapter.refetchStoreSubscription;
        if (!refetch) continue;
        const result = await this.storeClaimService.processStoreWebhook(
          provider,
          {
            provider: provider as unknown as PaymentProvider,
            eventId: this.reconciliationEventId(lineage.id, now),
            eventType: 'reconciliation',
            providerSubscriptionId: providerReference,
            occurredAt: now,
          },
          () => refetch.call(adapter, providerReference),
        );
        if (!this.isEligibleOutcome(result.status)) continue;
        await em.transactional((tx) =>
          tx.nativeUpdate(
            Subscription,
            {
              id: candidate.id,
              $or: [
                { lastStoreReconciledAt: null },
                { lastStoreReconciledAt: { $lt: now } },
              ],
            },
            { lastStoreReconciledAt: now },
          ),
        );
      } catch {
        this.logger.warn('Store reconciliation candidate failed');
      }
    }
  }

  private reconciliationEventId(lineageId: string, now: Date): string {
    return `reconciliation:${lineageId}:${Math.floor(
      now.getTime() / RECONCILIATION_INTERVAL_MS,
    )}`;
  }

  private lineageId(
    lineage:
      | Subscription['lineageId']
      | SubscriptionGoogleTokenAlias['lineageId'],
  ): string | undefined {
    return typeof lineage === 'string' ? lineage : lineage?.id;
  }

  private storeProvider(provider: string): StorePaymentProvider | undefined {
    if (provider === StorePaymentProvider.APPLE)
      return StorePaymentProvider.APPLE;
    if (provider === StorePaymentProvider.GOOGLE)
      return StorePaymentProvider.GOOGLE;
    return undefined;
  }

  private isEligibleOutcome(
    status: Awaited<
      ReturnType<StoreClaimService['processStoreWebhook']>
    >['status'],
  ): boolean {
    return (
      status === 'ok' || status === 'ignored_stale' || status === 'ignored_noop'
    );
  }
}
