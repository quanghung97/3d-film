import { Injectable, Inject } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionStatus } from '@/modules/payment/enums';

@Injectable()
export class SubscriptionExpiryTask {
  constructor(
    @InjectPinoLogger(SubscriptionExpiryTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  @Cron('0 */6 * * *') // every 6 hours
  async handleExpiry(): Promise<void> {
    // Fork a contextual EM for this tick
    const em = this.em.fork();

    await em.transactional(async (tx) => {
      const now = new Date();
      const graceDate = new Date(
        now.getTime() -
          this.config.payment.gracePeriodDays * 24 * 60 * 60 * 1000,
      );

      // Active/trialing/canceled past currentPeriodEnd → expired
      const expired = await tx.nativeUpdate(
        Subscription,
        {
          currentPeriodEnd: { $lt: now },
          status: {
            $in: [
              SubscriptionStatus.ACTIVE,
              SubscriptionStatus.TRIALING,
              SubscriptionStatus.CANCELED,
            ],
          },
        },
        { status: SubscriptionStatus.EXPIRED },
      );

      // Past_due past updatedAt + grace period → expired
      const pastDueExpired = await tx.nativeUpdate(
        Subscription,
        {
          status: SubscriptionStatus.PAST_DUE,
          updatedAt: { $lt: graceDate },
        },
        { status: SubscriptionStatus.EXPIRED },
      );

      if (expired > 0 || pastDueExpired > 0) {
        this.logger.info(
          `Expired ${expired} active + ${pastDueExpired} past_due subscriptions`,
        );
      }
    });
  }
}
