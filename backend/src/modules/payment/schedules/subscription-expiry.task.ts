import { Injectable, Inject } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '@/modules/payment/entities/subscription.entity';
import { SubscriptionStatus } from '@/modules/payment/enums';
import { isSubscriptionActive } from '@/modules/payment/services/subscription-status.util';
import { User } from '@/modules/users/entities/user.entity';
import { InterpretationLength } from '@/modules/onboarding/enums';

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

      // HIGH-27: capture which users are about to lose an active subscription
      // BEFORE the status flip below, so we can cap their stored
      // preferredInterpretationLength back to 'brief' once they no longer hold
      // any active subscription. LifeMapService already re-checks the tier at
      // generate-time (HIGH-11), so a stale 'detailed'/'balanced' preference
      // can never actually produce non-brief content — this closes the same
      // gap at the data level so the stored preference doesn't silently drift
      // from the user's real tier (e.g. what PATCH /users/me/preferences echoes back).
      const expiringActive = await tx.find(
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
        { fields: ['userId'] },
      );
      const expiringPastDue = await tx.find(
        Subscription,
        {
          status: SubscriptionStatus.PAST_DUE,
          updatedAt: { $lt: graceDate },
        },
        { fields: ['userId'] },
      );
      const affectedUserIds = [
        ...new Set(
          [...expiringActive, ...expiringPastDue].map((sub) => sub.userId),
        ),
      ];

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

      // HIGH-27 (cont.): a user can hold more than one subscription row (e.g.
      // across providers) — re-check, AFTER the flip above, whether any of the
      // affected users still hold another row that is still active before
      // capping. Reuses the same isSubscriptionActive predicate EntitlementService
      // uses, so "still active" means the same thing here as everywhere else.
      let cappedUsers = 0;
      if (affectedUserIds.length > 0) {
        const remaining = await tx.find(Subscription, {
          userId: { $in: affectedUserIds },
        });
        const stillActiveUserIds = new Set(
          remaining
            .filter((sub) =>
              isSubscriptionActive(
                sub,
                now,
                this.config.payment.gracePeriodDays,
              ),
            )
            .map((sub) => sub.userId),
        );
        const downgradedUserIds = affectedUserIds.filter(
          (id) => !stillActiveUserIds.has(id),
        );
        if (downgradedUserIds.length > 0) {
          cappedUsers = await tx.nativeUpdate(
            User,
            {
              id: { $in: downgradedUserIds },
              preferredInterpretationLength: {
                $ne: InterpretationLength.BRIEF,
              },
            },
            { preferredInterpretationLength: InterpretationLength.BRIEF },
          );
        }
      }

      if (expired > 0 || pastDueExpired > 0 || cappedUsers > 0) {
        this.logger.info(
          `Expired ${expired} active + ${pastDueExpired} past_due subscriptions; ` +
            `capped preferredInterpretationLength for ${cappedUsers} downgraded user(s)`,
        );
      }
    });
  }
}
