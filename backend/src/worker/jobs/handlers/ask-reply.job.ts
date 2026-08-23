import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import type { ChatRequest } from 'public-vedic-sdk';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';
import { AppException } from '@common/exceptions';
import { QuotaService } from '@common/quota';
import { OutboxService } from '@common/outbox';
import { NotificationType } from '@common/enums/notification-type.enum';

import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { JournalEntry } from '@/modules/journal/entities/journal-entry.entity';
import { LifeEvent } from '@/modules/rectification/entities/life-event.entity';

import { AskTurn } from '@/modules/ask/entities/ask-turn.entity';
import { AskSession } from '@/modules/ask/entities/ask-session.entity';
import { AskTurnStatus } from '@/modules/ask/enums';
import {
  ASK_MEMORY_WINDOW_DAYS,
  ASK_PREVIEW_MAX,
} from '@/modules/ask/constants';

/** Wire payload for the `ask-reply` SQS job. */
export type AskReplyCommand = { turnId: string };

const MS_PER_DAY = 24 * 60 * 60 * 1000;

/** Outbox `type` the relay dispatches when an ask-reply turn is refunded. */
const ASK_REPLY_FAILED_TYPE = 'ask-reply-failed';

/**
 * Answers a queued ASK_TURN via the partner chat, then notifies the user.
 *
 * Runs ONLY in the worker process (registered in JobModule). Lifecycle:
 *   - Idempotency guard: only `pending` turns are processed, so an SQS
 *     redelivery after a partial failure never double-refunds quota.
 *   - Success: stream chat → accumulate answer → persist (`answered`) → push
 *     an ASK_ANSWERED notification. No notification on failure.
 *   - Failure (no BirthData/customerId, or chat error): roll back the
 *     `ask-daily` quota reserved at send time, mark the turn `refunded`, and
 *     rethrow so SQS retries → DLQ.
 *
 * A 30-day memory window (journal entries, life events, prior answered turns)
 * is built ONLY here, and ONLY when `user.journalAiOptin` is true; it is folded
 * into the chat `message` since the SDK carries no separate context field.
 */
@Injectable()
@SqsJob({
  type: 'ask-reply',
  queue: 'ask-reply',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: 120,
  unique: true,
  uniqueBy: ['turnId'],
})
export class AskReplyJob implements SqsJobHandler {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly quota: QuotaService,
    private readonly notifications: NotificationService,
    private readonly outbox: OutboxService,
    @InjectPinoLogger(AskReplyJob.name) private readonly logger: PinoLogger,
  ) {}

  async handle(payload: AskReplyCommand): Promise<void> {
    const now = new Date();

    const turn = await this.em.findOne(AskTurn, { id: payload.turnId });
    if (!turn) {
      this.logger.warn(
        `ask-reply: turn ${payload.turnId} not found — skipping`,
      );
      return;
    }
    // Idempotency guard: only process turns still pending (quota reserved).
    if (turn.status !== AskTurnStatus.PENDING) return;

    const session = await this.em.findOne(AskSession, { id: turn.sessionId });
    if (!session) {
      // Orphaned turn (no owning session) — cannot identify the user to refund.
      turn.status = AskTurnStatus.REFUNDED;
      await this.em.flush();
      return;
    }
    const userId = session.userId;
    const user = await this.em.findOne(User, { id: userId });
    const tz = user?.timezone ?? 'UTC';

    const birth = await this.em.findOne(BirthData, { ownerUserId: userId });
    if (!user || !birth?.customerId) {
      // No customer/chart to chat against — refund and record the failure via
      // the outbox. We COMMIT (return, not throw): the handler runs inside the
      // worker's em.transactional, so a throw would roll back the refund and
      // leak the ask-daily quota (the bug we are fixing). A returned handler
      // commits the refund + outbox row atomically; the relay later notifies
      // the user of the failure.
      await this.refund(turn, userId, tz, now);
      this.outbox.enqueue(this.em, ASK_REPLY_FAILED_TYPE, {
        turnId: turn.id,
        userId,
      });
      return;
    }

    const memory = await this.buildMemoryContext(user, now);
    const message = memory ? `${memory}\n\n${turn.question}` : turn.question;

    let answer = '';
    try {
      const request: ChatRequest = {
        customerId: birth.customerId,
        message,
        // Response language: the user's selected language (from the LLM language
        // catalog) if the client sent one, else the profile language. core-vedic's
        // ChatRequest resolves the ISO code to a full name via `resolveLanguageName`.
        language: turn.language ?? user.language,
        currentTimezone: user.timezone,
        // Required on the chat's first turn (per the core-vedic ChatRequest
        // contract): the subject's CURRENT location, supplied by the mobile
        // device and persisted on the turn. Omitting them makes core-vedic
        // reject the call (observed as UNAUTHENTICATED) before the session is
        // created. Fall back to birth coordinates only when the client omits
        // them (mobile not yet sending current location).
        currentLatitude: turn.currentLatitude ?? birth.latitude,
        currentLongitude: turn.currentLongitude ?? birth.longitude,
        // `mode` is chosen by the mobile client and persisted on the turn
        // (defaults to `vedic`). core-vedic's ChatRequest accepts only
        // `vedic` | `western`, so we cast the stored string.
        mode: turn.mode ?? 'vedic',
        // Personal-agent voice: the user's selected persona (from the
        // listPersonas catalog) if the client sent one, else the default.
        personaId: turn.personaId ?? 'digital-soulmate',
      };
      for await (const ev of this.vedic.chat(request)) {
        if (ev.kind === 'text_delta') {
          answer += ev.event.content;
        } else if (ev.kind === 'error') {
          // The engine's own in-stream error carries the real failure reason
          // (e.g. upstream code/message). Surface it before normalizing so the
          // worker log is diagnosable — AI-001 alone hides partner-side causes.
          this.logger.error(
            `ask-reply: chat stream error for turn ${turn.id}: ${JSON.stringify(ev.event)}`,
          );
          throw new AppException('AI-001', 500);
        }
      }
    } catch (err) {
      // Preserve the upstream cause (transport/auth JyotishError, etc.) in the
      // log — normalizing to AI-001 would otherwise swallow it, leaving only a
      // generic "App Exception" in the worker and no way to diagnose Ask failures.
      this.logger.error(
        `ask-reply: chat failed for turn ${turn.id}: ${
          err instanceof Error ? `${err.name} (${err.message})` : String(err)
        }`,
      );
      // Refund + record the failure, then COMMIT (return, no throw). Same reason
      // as the no-customer branch: a throw rolls back the refund inside the
      // worker's em.transactional, leaking the ask-daily quota. The outbox row
      // lets the relay tell the user the answer failed.
      await this.refund(turn, userId, tz, now);
      this.outbox.enqueue(this.em, ASK_REPLY_FAILED_TYPE, {
        turnId: turn.id,
        userId,
      });
      return;
    }

    // Success — persist the answer.
    turn.answer = answer;
    turn.status = AskTurnStatus.ANSWERED;
    turn.answeredAt = now;
    await this.em.flush();

    // Notify (fire-and-forget; a push failure must not fail the job).
    try {
      await this.notifications.sendToUser({
        userId,
        type: NotificationType.ASK_ANSWERED,
        titleKey: 'notifications.ask-answered.title',
        bodyKey: 'notifications.ask-answered.body',
        args: { preview: answer.slice(0, ASK_PREVIEW_MAX) },
      });
    } catch (err) {
      this.logger.warn(
        `ask-reply: notification for turn ${turn.id} failed: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
    }
  }

  /** Roll back reserved quota and mark the turn refunded (idempotent). */
  private async refund(
    turn: AskTurn,
    userId: string,
    tz: string,
    now: Date,
  ): Promise<void> {
    if (turn.status === AskTurnStatus.PENDING) {
      await this.quota.rollback({ userId }, 'ask-daily', now, tz);
      turn.status = AskTurnStatus.REFUNDED;
      await this.em.flush();
    }
  }

  /**
   * 30-day memory window for `user`. Returns a context block (prefixed to the
   * chat message) or undefined when opt-in is off / nothing is found.
   */
  private async buildMemoryContext(
    user: User,
    now: Date,
  ): Promise<string | undefined> {
    if (!user.journalAiOptin) return undefined;

    const since = new Date(now.getTime() - ASK_MEMORY_WINDOW_DAYS * MS_PER_DAY);
    const blocks: string[] = [];

    const journal = await this.em.find(
      JournalEntry,
      { userId: user.id, entryTimestamp: { $gte: since } },
      { orderBy: { entryTimestamp: 'DESC' }, limit: 10 },
    );
    if (journal.length) {
      blocks.push(
        'Recent journal reflections:\n' +
          journal.map((j) => `- ${j.body}`).join('\n'),
      );
    }

    const sinceDate = since.toISOString().slice(0, 10); // YYYY-MM-DD for `date` col
    const lifeEvents = await this.em.find(
      LifeEvent,
      { userId: user.id, eventDate: { $gte: sinceDate } },
      { orderBy: { eventDate: 'DESC' }, limit: 10 },
    );
    if (lifeEvents.length) {
      blocks.push(
        'Significant life events:\n' +
          lifeEvents.map((e) => `- ${e.description}`).join('\n'),
      );
    }

    const sessions = await this.em.find(AskSession, { userId: user.id });
    const sessionIds = sessions.map((s) => s.id);
    if (sessionIds.length) {
      const turns = await this.em.find(
        AskTurn,
        {
          sessionId: { $in: sessionIds },
          status: AskTurnStatus.ANSWERED,
          answeredAt: { $gte: since },
        },
        { orderBy: { answeredAt: 'DESC' }, limit: 10 },
      );
      if (turns.length) {
        blocks.push(
          'Earlier questions you asked:\n' +
            turns
              .map((t) => `- Q: ${t.question}\n  A: ${t.answer ?? ''}`)
              .join('\n'),
        );
      }
    }

    return blocks.length
      ? `Context from the last ${ASK_MEMORY_WINDOW_DAYS} days:\n${blocks.join('\n\n')}`
      : undefined;
  }
}
