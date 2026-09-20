import { Inject, Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { QUOTA_READER, type QuotaReader } from '@common/quota/quota-reader';
import { Subscription } from '../entities/subscription.entity';
import type {
  PaymentStateSnapshotDto,
  PaymentSubscriptionSnapshotDto,
} from '../dto';
import type { StorePaymentProvider } from '../enums';

/** Reads the canonical Store projection without exposing Store identity material. */
@Injectable()
export class PaymentStateService {
  constructor(
    private readonly em: EntityManager,
    // Injected through the QuotaReader port, not QuotaService directly:
    // QuotaModule imports PaymentModule for ENTITLEMENT_READER, so importing
    // QuotaModule here would close a module cycle.
    @Inject(QUOTA_READER) private readonly quota: QuotaReader,
  ) {}

  async getSnapshot(userId: string): Promise<PaymentStateSnapshotDto> {
    const subscriptions = await this.em.find(
      Subscription,
      {
        lineageId: { currentOwnerUserId: userId },
      },
      {
        orderBy: { storeSnapshotAt: 'DESC' },
      },
    );

    const canonical = subscriptions.filter((subscription) =>
      Boolean(subscription.lineageId),
    );
    const latest = canonical.reduce<Subscription | null>(
      (current, candidate) => {
        if (!current) return candidate;
        return (candidate.storeSnapshotAt?.getTime() ?? 0) >
          (current.storeSnapshotAt?.getTime() ?? 0)
          ? candidate
          : current;
      },
      null,
    );

    // Read after the entitlement rows above: the quota limit depends on the
    // caller's tier, which the entitlement reader resolves from that same state.
    const conversationQuota = await this.quota.remaining(
      { userId },
      'conversation-daily',
    );

    return {
      entitlement: {
        plan: canonical.some(
          (subscription) => subscription.isEntitling === true,
        )
          ? 'pro'
          : 'free',
      },
      subscription: latest ? this.toSubscriptionSnapshot(latest) : null,
      conversationQuota,
    };
  }

  private toSubscriptionSnapshot(
    subscription: Subscription,
  ): PaymentSubscriptionSnapshotDto {
    return {
      provider: subscription.provider as unknown as StorePaymentProvider,
      currentProductId:
        subscription.currentProductId as PaymentSubscriptionSnapshotDto['currentProductId'],
      billingPeriod:
        subscription.billingPeriod as PaymentSubscriptionSnapshotDto['billingPeriod'],
      status: subscription.status,
      currentPeriodStart: subscription.currentPeriodStart.toISOString(),
      currentPeriodEnd: subscription.currentPeriodEnd!.toISOString(),
      autoRenewing: subscription.autoRenewing,
      pendingProductId:
        (subscription.pendingProductId as PaymentSubscriptionSnapshotDto['pendingProductId']) ??
        null,
      pendingEffectiveAt:
        subscription.pendingEffectiveAt?.toISOString() ?? null,
    };
  }
}
