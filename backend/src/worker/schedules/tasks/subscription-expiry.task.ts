import { Injectable, Inject } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { SCHEDULE_CONSTANTS } from '../schedule.constants';

@Injectable()
export class SubscriptionExpiryTask {
  constructor(
    @InjectPinoLogger(SubscriptionExpiryTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  @Cron(SCHEDULE_CONSTANTS.EXPIRY_CRON)
  async handleExpiry(): Promise<void> {
    await this.em.transactional(async (tx) => {
      let locked = false;
      try {
        const lockRows = await tx
          .getConnection()
          .execute(
            'SELECT pg_try_advisory_xact_lock(?, ?) AS locked',
            [
              SCHEDULE_CONSTANTS.EXPIRY_LOCK_KEY_1,
              SCHEDULE_CONSTANTS.EXPIRY_LOCK_KEY_2,
            ],
            'all',
            tx.getTransactionContext(),
          );
        locked = lockRows[0]?.locked ?? false;
      } catch (err) {
        this.logger.warn(`Expiry lock probe failed: ${String(err)}`);
        locked = false;
      }
      if (!locked) {
        this.logger.info('Expiry lock held by another pod — skipping');
        return;
      }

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
