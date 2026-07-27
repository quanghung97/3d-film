import { Injectable, Logger, Inject } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '../entities/subscription.entity';
import { SubscriptionStatus } from '../enums';
import { PAYMENT_CONSTANTS } from '../constants';

@Injectable()
export class SubscriptionExpiryTask {
  private readonly logger = new Logger(SubscriptionExpiryTask.name);

  constructor(
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  @Cron(PAYMENT_CONSTANTS.EXPIRY_CRON)
  async handleExpiry(): Promise<void> {
    // Multi-pod safety: a cross-instance advisory lock so only one pod runs the
    // sweep at a time. `pg_try_advisory_xact_lock` is held for the WHOLE
    // transaction and auto-releases at its end (a crashed pod can't strand it).
    //
    // The probe MUST run on the transaction's own connection and inside
    // em.transactional — a bare getConnection().execute() runs in autocommit, so
    // the xact lock would be released the instant that SELECT returns, before
    // the sweep runs, serializing nothing (the original acquireLock/releaseLock
    // had this bug). Mirrors ReminderScheduler / SqsWorkerService's unique lock.
    await this.em.transactional(async (tx) => {
      // On a transient DB error the probe returns false (treated as "lock busy")
      // rather than aborting the whole tick — matching the old acquireLock behavior.
      let locked = false;
      try {
        const lockRows = await tx
          .getConnection()
          .execute(
            'SELECT pg_try_advisory_xact_lock(?, ?) AS locked',
            [
              PAYMENT_CONSTANTS.EXPIRY_LOCK_KEY_1,
              PAYMENT_CONSTANTS.EXPIRY_LOCK_KEY_2,
            ],
            'all',
            tx.getTransactionContext(),
          );
        locked = lockRows[0]?.locked ?? false;
      } catch {
        locked = false;
      }
      if (!locked) {
        this.logger.log('Expiry lock held by another pod — skipping');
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
        this.logger.log(
          `Expired ${expired} active + ${pastDueExpired} past_due subscriptions`,
        );
      }
    });
  }
}
