import { Injectable } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import type { PersonaId } from 'public-vedic-sdk';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';
import { AppException } from '@common/exceptions';
import { OutboxService } from '@common/outbox';
import { NotificationType } from '@common/enums/notification-type.enum';

import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { User } from '@/modules/users/entities/user.entity';
import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';

import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SynastryWallet } from '@/modules/synastry/entities/synastry-wallet.entity';
import { SynastryTurn } from '@/modules/synastry/entities/synastry-turn.entity';
import { SynastryStreamEvent } from '@/modules/synastry/entities/synastry-stream-event.entity';
import {
  SynastryStreamEventKind,
  SynastryTurnStatus,
} from '@/modules/synastry/enums';
import {
  SYNASTRY_DEFAULT_PERSONA_ID,
  SYNASTRY_REPLY_FAILED_TYPE,
  SYNASTRY_STREAM_CHUNK_MIN_CHARS,
} from '@/modules/synastry/constants';

/** Wire payload for the `synastry-reply` SQS job. */
export type SynastryReplyCommand = {
  turnId: string;
  /** Absent on jobs queued before the reading-voice contract change. */
  readingVoice?: InterpretationStyle;
};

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

  /**
   * Maps the onboarding `InterpretationStyle` (underscore-separated) to the
   * engine's `PersonaId` (hyphen-separated) — NOT a pure underscore→hyphen
   * swap (`classic_jyotishi` -> `classical-jyotishi`). Mirrors
   * `ConversationService.personaIdFor`'s exhaustive switch. Falls back to the
   * engine's own default (`digital-soulmate`) for an unmapped or missing
   * preference.
   */
  private mapPersonaId(style?: InterpretationStyle): PersonaId {
    switch (style) {
      case InterpretationStyle.DIGITAL_SOULMATE:
        return 'digital-soulmate';
      case InterpretationStyle.BEGINNER_FRIENDLY:
        return 'beginner-friendly';
      case InterpretationStyle.POETIC_STORYTELLER:
        return 'poetic-storyteller';
      case InterpretationStyle.CLASSIC_JYOTISHI:
        return 'classical-jyotishi';
      case InterpretationStyle.PRACTICAL_COACH:
        return 'practical-coach';
      case InterpretationStyle.WARM_FRIEND:
        return 'warm-friend';
      default:
        return SYNASTRY_DEFAULT_PERSONA_ID;
    }
  }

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
    // Coalescing buffer for the replayable frames written alongside `answer`.
    // core-vedic emits token-sized deltas; one encrypted row per token would
    // multiply writes for no visible gain, since the client reveals the text
    // with a typewriter either way.
    let pending = '';
    let sequence = 0;
    const appendFrame = async (
      kind: SynastryStreamEventKind,
      data: { content?: string; payload?: Record<string, unknown> },
    ) => {
      sequence += 1;
      em.persist(
        em.create(
          SynastryStreamEvent,
          { turnId: turn.id, sequence, kind, ...data },
          { partial: true },
        ),
      );
      // Flush per frame so the SSE reader can tail this turn while the job is
      // still running — a single flush at the end would defeat the stream.
      await em.flush();
    };
    const flushPending = async () => {
      if (pending.length === 0) return;
      const content = pending;
      pending = '';
      await appendFrame(SynastryStreamEventKind.TEXT_DELTA, { content });
    };

    try {
      const request = {
        compatibilityId: turn.compatibilityId,
        mode: turn.astrologyMode as 'vedic' | 'western',
        language,
        windowPreset: turn.dashaWindowPreset,
        personaId: this.mapPersonaId(
          payload.readingVoice ?? user?.preferredInterpretationStyle,
        ),
      };
      for await (const ev of this.vedic.compatibilityNarrative(request)) {
        if (ev.kind === 'text_delta') {
          answer += ev.event.content;
          pending += ev.event.content;
          if (pending.length >= SYNASTRY_STREAM_CHUNK_MIN_CHARS) {
            await flushPending();
          }
        } else if (ev.kind === 'error') {
          this.logger.error(
            `synastry-reply: narrative stream error for turn ${turn.id}: ${JSON.stringify(ev.event)}`,
          );
          throw new AppException('AI-001', 503);
        }
      }
      await flushPending();
    } catch (err) {
      this.logger.error(
        `synastry-reply: narrative failed for turn ${turn.id}: ${
          err instanceof Error ? `${err.name} (${err.message})` : String(err)
        }`,
      );
      // Terminate any open reader. Identifier-only payload — a failed stream
      // must not leak the partial narrative it already produced.
      try {
        await appendFrame(SynastryStreamEventKind.ERROR, {
          payload: { code: 'AI-001' },
        });
      } catch (frameErr) {
        this.logger.warn(
          `synastry-reply: error frame for turn ${turn.id} failed: ${frameErr}`,
        );
      }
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

    // Seal the answer and record the owed notification in the same short commit.
    const isPremium = await this.wallet.isPremiumTier(turn.userId);
    const notificationId = await em.transactional(async (tx) => {
      const current = await tx.findOne(
        SynastryTurn,
        { id: turn.id },
        {
          lockMode: LockMode.PESSIMISTIC_WRITE,
        },
      );
      if (!current || current.status !== SynastryTurnStatus.PENDING)
        return null;
      const wallet = await tx.findOne(SynastryWallet, { id: current.walletId });
      current.resultText = answer;
      current.interpretationLength =
        user?.preferredInterpretationLength !== InterpretationLength.BRIEF &&
        !isPremium
          ? InterpretationLength.BRIEF
          : user?.preferredInterpretationLength;
      current.contentLocked = current.contentLocked || !!wallet?.contentLocked;
      current.status = SynastryTurnStatus.ANSWERED_SEALED;
      current.answeredAt = now;
      const id = await this.notifications.recordIntent(tx, current.userId, {
        dedupKey: `synastry-answered:${current.id}`,
        dueAt: new Date(),
        payload: {
          userId: current.userId,
          type: NotificationType.SYNASTRY_ANSWERED,
          titleKey: 'notifications.synastry-answered.title',
          bodyKey: 'notifications.synastry-answered.body',
          data: {
            action: {
              version: 1,
              type: 'synastry_letters',
              turnId: current.id,
            },
          },
        },
      });
      await tx.flush();
      return id;
    });
    if (!notificationId) return;

    // Terminal frame — lets a reader that was tailing this turn stop cleanly
    // instead of polling until the turn's status changes.
    try {
      await appendFrame(SynastryStreamEventKind.DONE, {});
    } catch (err) {
      this.logger.warn(
        `synastry-reply: done frame for turn ${turn.id} failed: ${err}`,
      );
    }

    try {
      await this.notifications.dispatchPending([notificationId]);
    } catch (err) {
      this.logger.warn(
        `synastry-reply: notification for turn ${turn.id} failed: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
    }
  }
}
