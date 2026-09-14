import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { Subscription } from '../entities/subscription.entity';
import type {
  PaymentStateSnapshotDto,
  PaymentSubscriptionSnapshotDto,
} from '../dto';
import type { StorePaymentProvider } from '../enums';

/** Reads the canonical Store projection without exposing Store identity material. */
@Injectable()
export class PaymentStateService {
  constructor(private readonly em: EntityManager) {}

  async getSnapshot(userId: string): Promise<PaymentStateSnapshotDto> {
    const subscriptions = await this.em.find(
      Subscription,
      {
        lineageId: { currentOwnerUserId: userId },
      } as any,
      {
        orderBy: { storeSnapshotAt: 'DESC' },
      },
    );

    const canonical = subscriptions.filter((subscription) =>
      Boolean(subscription.lineageId),
    );
    const latest = canonical.reduce<Subscription | null>((current, candidate) => {
      if (!current) return candidate;
      return (candidate.storeSnapshotAt?.getTime() ?? 0) >
        (current.storeSnapshotAt?.getTime() ?? 0)
        ? candidate
        : current;
    }, null);

    return {
      entitlement: {
        plan: canonical.some((subscription) => subscription.isEntitling === true)
          ? 'pro'
          : 'free',
      },
      subscription: latest ? this.toSubscriptionSnapshot(latest) : null,
    };
  }

  private toSubscriptionSnapshot(
    subscription: Subscription,
  ): PaymentSubscriptionSnapshotDto {
    return {
      provider: subscription.provider as unknown as StorePaymentProvider,
      currentProductId: subscription.currentProductId as PaymentSubscriptionSnapshotDto['currentProductId'],
      billingPeriod: subscription.billingPeriod as PaymentSubscriptionSnapshotDto['billingPeriod'],
      status: subscription.status,
      currentPeriodStart: subscription.currentPeriodStart.toISOString(),
      currentPeriodEnd: subscription.currentPeriodEnd!.toISOString(),
      autoRenewing: subscription.autoRenewing,
      pendingProductId:
        (subscription.pendingProductId as PaymentSubscriptionSnapshotDto['pendingProductId']) ??
        null,
      pendingEffectiveAt: subscription.pendingEffectiveAt?.toISOString() ?? null,
    };
  }
}
