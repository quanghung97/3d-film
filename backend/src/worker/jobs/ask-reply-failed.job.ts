import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';
import { NotificationType } from '@common/enums/notification-type.enum';

import { NotificationService } from '@/modules/notifications/services/notification.service';
import { Notification } from '@/modules/notifications/entities/notification.entity';
import { AskTurn } from '@/modules/ask/entities/ask-turn.entity';
import { ASK_PREVIEW_MAX } from '@/modules/ask/constants';

/** Wire payload for the `ask-reply-failed` SQS job (emitted via the outbox). */
export type AskReplyFailedCommand = { turnId: string; userId: string };

/**
 * Notifies the user that an `ask-reply` turn was refunded (chat failed).
 *
 * Runs ONLY in the worker process. The `ask-reply` job writes an outbox row of
 * this `type` when it refunds a turn; the OutboxRelay (Schedule process) later
 * dispatches it here. Keeping the notification here — rather than inline in the
 * `ask-reply` handler — means the refund commits independently of the (FCM)
 * push, and a push failure never un-refunds the turn. `unique` by `turnId`
 * absorbs any duplicate relay publish.
 */
@Injectable()
@SqsJob({
  type: 'ask-reply-failed',
  queue: 'ask-reply-failed',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: 60,
  unique: true,
  uniqueBy: ['turnId'],
})
export class AskReplyFailedJob implements SqsJobHandler {
  constructor(
    private readonly em: EntityManager,
    private readonly notifications: NotificationService,
    @InjectPinoLogger(AskReplyFailedJob.name)
    private readonly logger: PinoLogger,
  ) {}

  async handle(payload: AskReplyFailedCommand): Promise<void> {
    let preview = '';
    const turn = await this.em.findOne(AskTurn, { id: payload.turnId });
    if (turn) {
      preview = turn.question.slice(0, ASK_PREVIEW_MAX);
    }

    // Idempotent on SQS at-least-once redelivery: the `unique` flag is
    // best-effort and does not guarantee a single delivery (LocalStack/AWS may
    // redeliver). Skip if an `ask-failed` notification for this turn already
    // exists — otherwise a redelivery would create a duplicate. `turnId` lives
    // in `data.args` (stripped from the client feed DTO), so it dedupes without
    // leaking the turn id to clients.
    const alreadySent = await this.em
      .qb(Notification, 'n')
      .where({ userId: payload.userId, type: NotificationType.ASK_FAILED })
      .andWhere(`n.data->'args'->>'turnId' = ?`, [payload.turnId])
      .limit(1)
      .getCount();
    if (alreadySent > 0) {
      this.logger.debug(
        `ask-reply-failed: notification for turn ${payload.turnId} already sent; skipping`,
      );
      return;
    }

    // Fire-and-forget; a push failure must not fail the job.
    try {
      await this.notifications.sendToUser({
        userId: payload.userId,
        type: NotificationType.ASK_FAILED,
        titleKey: 'notifications.ask-failed.title',
        bodyKey: 'notifications.ask-failed.body',
        args: { preview, turnId: payload.turnId },
      });
    } catch (err) {
      this.logger.warn(
        `ask-reply-failed: notification for turn ${payload.turnId} failed: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
    }
  }
}
