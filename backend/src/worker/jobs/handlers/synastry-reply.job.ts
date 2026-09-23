import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';
import { AppException } from '@common/exceptions';
import { OutboxService } from '@common/outbox';
import { NotificationType } from '@common/enums/notification-type.enum';

import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { User } from '@/modules/users/entities/user.entity';

import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SynastryWallet } from '@/modules/synastry/entities/synastry-wallet.entity';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SynastryTurnStatus } from '@/modules/synastry/enums';
import { SYNASTRY_REPLY_FAILED_TYPE } from '@/modules/synastry/constants';

/** Wire payload for the `synastry-reply` SQS job. */
export type SynastryReplyCommand = { turnId: string };

/**
 * Answers a queued SYNASTRY_TURN by streaming the compatibility narrative from
 * core-vedic, then notifies the user.
 *
 * Runs ONLY in the worker process. Lifecycle mirrors the durable conversation
 * generation pattern:
 *   - Idempotency guard: only `pending` turns are processed, so an SQS
 *     redelivery after a partial failure never double-refunds the pool.
 *   - Success: stream narrative → accumulate answer → persist (`answered_sealed`,
 *     encrypted at rest via PRIN-006) → push SYNASTRY_ANSWERED.
 *   - Failure (no customer/chart, or narrative error): refund the pool (PRIN-007)
 *     and enqueue a `synastry-reply-failed` outbox row, then COMMIT (return, not
 *     throw) so the refund + outbox row commit atomically — the relay later
 *     notifies the user of the failure. A throw would roll back the refund inside
 *     the worker's `em.transactional`, leaking the spent turn.
 */
@Injectable()
@SqsJob({
  type: 'synastry-reply',
  queue: 'synastry-reply',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: 120,
  unique: true,
  uniqueBy: ['turnId'],
})
export class SynastryReplyJob implements SqsJobHandler {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly wallet: SynastryWalletService,
    private readonly notifications: NotificationService,
    private readonly outbox: OutboxService,
    @InjectPinoLogger(SynastryReplyJob.name)
    private readonly logger: PinoLogger,
  ) {}

  async handle(payload: SynastryReplyCommand): Promise<void> {
    // Queue handlers have no HTTP request context; every ORM operation must
    // use a per-job fork rather than the injected global EntityManager.
    const em = this.em.fork();
    const now = new Date();

    const turn = await em.findOne(SynastryTurn, { id: payload.turnId });
    if (!turn) {
      this.logger.warn(
        `synastry-reply: turn ${payload.turnId} not found — skipping`,
      );
      return;
    }
    // Idempotency guard: only process turns still pending (pool spent).
    if (turn.status !== SynastryTurnStatus.PENDING) return;

    const user = await em.findOne(User, { id: turn.userId });
    const language = user?.language ?? 'en';

    let answer = '';
    try {
      const request = {
        compatibilityId: turn.compatibilityId,
        mode: turn.astrologyMode as 'vedic' | 'western',
        language,
      };
      for await (const ev of this.vedic.compatibilityNarrative(request)) {
        if (ev.kind === 'text_delta') {
          answer += ev.event.content;
        } else if (ev.kind === 'error') {
          this.logger.error(
            `synastry-reply: narrative stream error for turn ${turn.id}: ${JSON.stringify(ev.event)}`,
          );
          throw new AppException('AI-001', 503);
        }
      }
    } catch (err) {
      this.logger.error(
        `synastry-reply: narrative failed for turn ${turn.id}: ${
          err instanceof Error ? `${err.name} (${err.message})` : String(err)
        }`,
      );
      // Refund + record the failure, then COMMIT (return, no throw).
      await this.wallet.refund(turn);
      // `refund` updates the fork-owned turn object while its wallet mutation
      // runs in the wallet service's transaction; flush the turn through this
      // job's EM before recording the identifier-only outbox payload.
      await em.flush();
      this.outbox.enqueue(em, SYNASTRY_REPLY_FAILED_TYPE, {
        turnId: turn.id,
        userId: turn.userId,
      });
      return;
    }

    // Success — persist the sealed (encrypted at rest) answer.
    turn.resultText = answer;
    // A Free wallet may still read its permitted teaser. Only an entitlement
    // loss recorded by the wallet locks a newly completed turn. Re-read the
    // wallet after streaming so a pending Pro turn is sealed if a downgrade
    // committed while the narrative was being generated.
    const wallet = await em.findOne(SynastryWallet, { id: turn.walletId });
    turn.contentLocked = turn.contentLocked || !!wallet?.contentLocked;
    turn.status = SynastryTurnStatus.ANSWERED_SEALED;
    turn.answeredAt = now;
    await em.flush();

    try {
      await this.notifications.sendToUser({
        userId: turn.userId,
        type: NotificationType.SYNASTRY_ANSWERED,
        titleKey: 'notifications.synastry-answered.title',
        bodyKey: 'notifications.synastry-answered.body',
        // IDENTIFIER ONLY — the narrative is CONTENT and must not ride the
        // durable SQS payload. The notification worker resolves the preview
        // from `synastry_turns.result_text` at send time.
        args: { turnId: turn.id },
      });
    } catch (err) {
      this.logger.warn(
        `synastry-reply: notification for turn ${turn.id} failed: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
    }
  }
}
