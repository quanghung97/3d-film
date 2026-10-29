import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';
import { NotificationType } from '@common/enums/notification-type.enum';

import { NotificationService } from '@/modules/notifications/services/notification.service';
import { Notification } from '@/modules/notifications/entities/notification.entity';

/** Wire payload for the `synastry-reply-failed` SQS job (emitted via the outbox). */
export type SynastryReplyFailedCommand = {
  turnId: string;
  userId: string;
  /** Absent on legacy jobs; only true proves a credit was applied. */
  refundApplied?: boolean;
};

/**
 * Notifies the user that a `synastry-reply` narrative failed, confirming a refund
 * only when the producer recorded an applied credit.
 *
 * Runs ONLY in the worker process. The `synastry-reply` job writes an outbox row
 * of this `type` when generation fails, recording whether a refund was applied;
 * the OutboxRelay (Schedule process) later dispatches it here. Keeping the notification here — rather than inline in the
 * `synastry-reply` handler — means the refund commits independently of the (FCM)
 * push, and a push failure never un-refunds the turn. `unique` by `turnId`
 * absorbs any duplicate relay publish; a pre-existing SYNASTRY_FAILED
 * notification for this turn is the second guard against a duplicate.
 */
@Injectable()
@SqsJob({
  type: 'synastry-reply-failed',
  queue: 'synastry-reply-failed',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: 60,
  unique: true,
  uniqueBy: ['turnId'],
})
export class SynastryReplyFailedJob implements SqsJobHandler {
  constructor(
    private readonly em: EntityManager,
    private readonly notifications: NotificationService,
    @InjectPinoLogger(SynastryReplyFailedJob.name)
    private readonly logger: PinoLogger,
  ) {}

  async handle(payload: SynastryReplyFailedCommand): Promise<void> {
    // Idempotent on SQS at-least-once redelivery: skip if a SYNASTRY_FAILED
    // notification for this turn already exists. `turnId` lives in `data.args`
    // (stripped from the client feed DTO), so it dedupes without leaking it.
    const alreadySent = await this.em
      .qb(Notification, 'n')
      .where({ userId: payload.userId, type: NotificationType.SYNASTRY_FAILED })
      .andWhere(`n.data->'args'->>'turnId' = ?`, [payload.turnId])
      .limit(1)
      .getCount();
    if (alreadySent > 0) {
      this.logger.debug(
        `synastry-reply-failed: notification for turn ${payload.turnId} already sent; skipping`,
      );
      return;
    }

    try {
      await this.notifications.sendToUser({
        userId: payload.userId,
        type: NotificationType.SYNASTRY_FAILED,
        titleKey: 'notifications.synastry-failed.title',
        bodyKey:
          payload.refundApplied === true
            ? 'notifications.synastry-failed.body'
            : 'notifications.synastry-failed.body-no-refund',
        // IDENTIFIER ONLY — failed turns have no narrative to preview.
        args: { turnId: payload.turnId },
      });
    } catch (err) {
      this.logger.warn(
        `synastry-reply-failed: notification for turn ${payload.turnId} failed: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
    }
  }
}
