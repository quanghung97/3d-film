import { Injectable, Inject } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type { EntitlementReader } from '@common/security/entitlement-reader';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '../entities/subscription.entity';
import { SubscriptionStatus } from '../enums';

@Injectable()
export class EntitlementService implements EntitlementReader {
  constructor(
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  async isPremium(userId: string): Promise<boolean> {
    return this.computeIsPremium(userId);
  }

  async invalidate(_userId: string): Promise<void> {
    // no-op: cache removed; DB is queried directly on every call
  }

  private async computeIsPremium(userId: string): Promise<boolean> {
    const now = new Date();

    const sub = await this.em.findOne(
      Subscription,
      {
        userId,
        currentPeriodEnd: { $gt: now },
      },
      { orderBy: { currentPeriodEnd: 'DESC' } },
    );

    if (!sub) return false;

    // Active or trialing → premium
    if (
      sub.status === SubscriptionStatus.ACTIVE ||
      sub.status === SubscriptionStatus.TRIALING
    ) {
      return true;
    }

    // Past_due within grace period → still premium
    if (sub.status === SubscriptionStatus.PAST_DUE) {
      const graceEnd = new Date(
        sub.updatedAt.getTime() +
          this.config.payment.gracePeriodDays * 24 * 60 * 60 * 1000,
      );
      if (graceEnd > now) return true;
    }

    return false;
  }
}
