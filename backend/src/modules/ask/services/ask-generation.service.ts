import { Injectable, Optional } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import type { ChatEvent, ChatRequest } from 'public-vedic-sdk';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { QuotaService } from '@common/quota';

import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { LifeEvent } from '@/modules/rectification/entities/life-event.entity';
import { JournalEntry } from '@/modules/journal/entities/journal-entry.entity';
import { User } from '@/modules/users/entities/user.entity';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';

import { ASK_MEMORY_WINDOW_DAYS } from '../constants';
import { AskConversation } from '../entities/ask-conversation.entity';
import { AskMessage } from '../entities/ask-message.entity';
import { AskStreamEvent } from '../entities/ask-stream-event.entity';
import {
  AskMessageRole,
  AskMessageStatus,
  AskQuotaState,
  AskStreamEventKind,
} from '../enums';

/** Wire type consumed by the generation job. */
export type AskGenerateReplyCommand = { assistantMessageId: string };

/**
 * Generation lease and retry policy. The SQS handler has a shorter timeout;
 * this lease is renewed after every durable write so a slow stream can keep
 * ownership without holding one database transaction open.
 */
export const ASK_GENERATION_LEASE_MS = 2 * 60 * 1000;
export const ASK_GENERATION_MAX_ATTEMPTS = 3;
export const ASK_GENERATION_BATCH_SIZE = 100;
export const ASK_GENERATION_DISPATCH_DELAY_SECONDS = 5;
export const ASK_STREAM_EVENT_RETENTION_MS = 24 * 60 * 60 * 1000;

const STATUS_QUEUED = AskMessageStatus.QUEUED;
const STATUS_GENERATING = AskMessageStatus.GENERATING;
const STATUS_COMPLETED = AskMessageStatus.COMPLETED;
const STATUS_FAILED = AskMessageStatus.FAILED;
const ROLE_USER = AskMessageRole.USER;
const ROLE_ASSISTANT = AskMessageRole.ASSISTANT;
const QUOTA_RESERVED = AskQuotaState.RESERVED;
const QUOTA_CONSUMED = AskQuotaState.CONSUMED;
const QUOTA_REFUNDED = AskQuotaState.REFUNDED;
const EVENT_STATUS = AskStreamEventKind.STATUS;
const EVENT_TEXT_DELTA = AskStreamEventKind.TEXT_DELTA;
const EVENT_DONE = AskStreamEventKind.DONE;
const EVENT_ERROR = AskStreamEventKind.ERROR;
const AI_FAILURE_CODE = 'AI-001';
const MS_PER_DAY = 24 * 60 * 60 * 1000;

type AskMessageRecord = {
  id: string;
  conversationId: string;
  role?: AskMessageRole;
  ordinal?: number;
  content?: string | null;
  status?: AskMessageStatus;
  replyToMessageId?: string | null;
  quotaState?: AskQuotaState | null;
  quotaKey?: string | null;
  attemptCount?: number;
  leaseUntil?: Date | null;
  latestEventSequence?: number;
  completedAt?: Date | null;
  failedAt?: Date | null;
  failureCode?: string | null;
  createdAt?: Date;
  [key: string]: unknown;
};

type AskConversationRecord = {
  id: string;
  userId: string;
  engineSessionId?: string | null;
  mode?: string | null;
  personaId?: string | null;
  language?: string | null;
  currentLatitude?: number | null;
  currentLongitude?: number | null;
  [key: string]: unknown;
};

type AskUserRecord = User & { [key: string]: unknown };

type GenerationClaim = {
  assistantMessageId: string;
  conversationId: string;
  replyToMessageId?: string | null;
  attemptCount: number;
};

type GenerationContext = {
  assistant: AskMessageRecord;
  conversation: AskConversationRecord;
  user: AskUserRecord;
  userMessage: AskMessageRecord;
  request: ChatRequest;
};

/** Internal marker for an expected partner/account failure. */
class AskGenerationFailure extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'AskGenerationFailure';
  }
}

/**
 * Owns the durable bridge between an Ask assistant message and core-vedic.
 *
 * Every method that writes generation state uses a short transaction. In
 * particular, this service deliberately does not rely on `@SqsJob({ unique })`:
 * that wrapper keeps one transaction open for the whole handler and would hide
 * partial output from the resumable SSE reader.
 */
@Injectable()
export class AskGenerationService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly quota: QuotaService,
    @Optional()
    @InjectPinoLogger(AskGenerationService.name)
    private readonly logger?: PinoLogger,
  ) {}

  /**
   * Claim and generate one assistant message. Duplicate commands are a no-op
   * when the conditional queued→generating claim is lost to another worker.
   * Expected provider failures are finalized and returned successfully so SQS
   * does not replay a deliberately failed generation. Database/process errors
   * are allowed to throw, leaving the lease for reconciliation.
   */
  async generate(assistantMessageId: string): Promise<void> {
    const claim = await this.claim(assistantMessageId);
    if (!claim) return;

    let context: GenerationContext;
    try {
      context = await this.resolveContext(claim);
    } catch (error) {
      if (!(error instanceof AskGenerationFailure)) throw error;
      await this.finalizeFailure(assistantMessageId, error, claim.attemptCount);
      return;
    }

    let stream: AsyncIterable<ChatEvent>;
    try {
      stream = this.vedic.chat(context.request);
    } catch (error) {
      await this.finalizeFailure(assistantMessageId, error, claim.attemptCount);
      return;
    }

    try {
      let terminal = false;
      for await (const event of stream) {
        if (event.kind === 'session_started') {
          const owned = await this.storeEngineSession(
            context.conversation.id,
            assistantMessageId,
            event.event.sessionId,
            claim.attemptCount,
          );
          if (!owned) return;
          continue;
        }

        // Reasoning is model-internal metadata. It is intentionally ignored;
        // no database row, stream event, log line, or push payload contains it.
        if (event.kind === 'reasoning_delta') continue;

        if (event.kind === 'text_delta') {
          if (!event.event.content) continue;
          const owned = await this.appendTextDelta(
            assistantMessageId,
            event.event.content,
            claim.attemptCount,
          );
          if (!owned) return;
          continue;
        }

        if (event.kind === 'error') {
          throw new AskGenerationFailure(
            event.event.message || `core-vedic returned ${event.event.code}`,
          );
        }

        if (event.kind === 'done') {
          terminal = true;
          const completed = await this.complete(
            assistantMessageId,
            claim.attemptCount,
          );
          if (!completed) return;
          break;
        }
      }

      // A stream that closes without a done event, or a done event with no
      // persisted text, is a provider failure and must be refunded.
      if (!terminal) {
        throw new AskGenerationFailure('core-vedic stream ended without done');
      }
    } catch (error) {
      await this.finalizeFailure(assistantMessageId, error, claim.attemptCount);
    }
  }

  /**
   * Reconcile one expired generation lease. Empty attempts within the retry
   * budget return to QUEUED; partial output (or exhausted attempts) is a
   * terminal FAILED result and goes through the exactly-once refund path.
   */
  async reconcileExpired(
    assistantMessageId: string,
  ): Promise<'requeued' | 'failed' | 'ignored'> {
    const em = this.contextEm();
    let expiredAttempt: number | undefined;
    const result = await em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        AskMessage,
        { id: assistantMessageId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as AskMessageRecord | null;
      if (!assistant || assistant.status !== STATUS_GENERATING) {
        return 'ignored' as const;
      }
      if (assistant.leaseUntil && assistant.leaseUntil.getTime() > Date.now()) {
        return 'ignored' as const;
      }

      const hasPartial = Boolean(assistant.content);
      const attempts = Number(assistant.attemptCount ?? 0);
      if (!hasPartial && attempts < ASK_GENERATION_MAX_ATTEMPTS) {
        assistant.status = STATUS_QUEUED;
        assistant.leaseUntil = null;
        assistant.nextDispatchAt = new Date();
        await tx.flush();
        return 'requeued' as const;
      }
      expiredAttempt = attempts;
      return 'failed' as const;
    });

    if (result === 'failed') {
      await this.finalizeFailure(
        assistantMessageId,
        new AskGenerationFailure('generation lease expired'),
        expiredAttempt,
      );
    }
    return result;
  }

  /** Public helper used by focused tests and scheduler wiring. */
  async recoverExpired(assistantMessageId: string) {
    return this.reconcileExpired(assistantMessageId);
  }

  private async claim(
    assistantMessageId: string,
  ): Promise<GenerationClaim | null> {
    const em = this.contextEm();
    return em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        AskMessage,
        { id: assistantMessageId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as AskMessageRecord | null;
      if (!assistant) {
        this.logger?.warn?.(
          `ask-generate-reply: assistant message ${assistantMessageId} not found`,
        );
        return null;
      }
      if (
        (assistant.role && assistant.role !== ROLE_ASSISTANT) ||
        assistant.status !== STATUS_QUEUED
      ) {
        return null;
      }

      const now = new Date();
      const attemptCount = Number(assistant.attemptCount ?? 0) + 1;
      assistant.status = STATUS_GENERATING;
      assistant.attemptCount = attemptCount;
      assistant.leaseUntil = new Date(now.getTime() + ASK_GENERATION_LEASE_MS);
      this.appendEventInTransaction(tx, assistant, EVENT_STATUS, {
        status: STATUS_GENERATING,
      });
      await tx.flush();

      return {
        assistantMessageId,
        conversationId: assistant.conversationId,
        replyToMessageId: assistant.replyToMessageId,
        attemptCount,
      };
    });
  }

  private async resolveContext(
    claim: GenerationClaim,
  ): Promise<GenerationContext> {
    const em = this.contextEm();
    const assistant = (await em.findOne(AskMessage, {
      id: claim.assistantMessageId,
    })) as unknown as AskMessageRecord | null;
    if (!assistant) throw new AskGenerationFailure('assistant message missing');

    const conversation = (await em.findOne(AskConversation, {
      id: claim.conversationId,
    })) as unknown as AskConversationRecord | null;
    if (!conversation) {
      throw new AskGenerationFailure('conversation missing');
    }

    const user = (await em.findOne(User, {
      id: conversation.userId,
    })) as AskUserRecord | null;
    if (!user) throw new AskGenerationFailure('account missing');

    const userMessage = await this.findReplyMessage(em, assistant);
    if (!userMessage) throw new AskGenerationFailure('user message missing');

    const isFirstTurn = !conversation.engineSessionId;
    const birth = isFirstTurn
      ? await em.findOne(BirthData, { ownerUserId: conversation.userId })
      : null;
    if (isFirstTurn && !birth?.customerId) {
      throw new AskGenerationFailure('customer chart missing');
    }

    const localContext = await this.buildConversationContext(
      em,
      conversation.id,
      assistant,
    );
    const memory = await this.buildMemoryContext(em, user);
    const prefix = [memory, localContext].filter(Boolean).join('\n\n');
    const message = prefix
      ? `${prefix}\n\n${userMessage.content ?? ''}`
      : (userMessage.content ?? '');

    const request: ChatRequest = {
      message,
      mode: (conversation.mode ?? 'western') as ChatRequest['mode'],
      language: conversation.language ?? user.language,
      personaId: (conversation.personaId ??
        'digital-soulmate') as ChatRequest['personaId'],
    };

    if (isFirstTurn) {
      request.customerId = birth!.customerId;
      request.currentTimezone = user.timezone;
      request.currentLatitude = conversation.currentLatitude ?? undefined;
      request.currentLongitude = conversation.currentLongitude ?? undefined;
    } else {
      // The engine session id is server-owned. It is the only session id ever
      // forwarded on a follow-up; the conversation UUID is never sent to core.
      request.sessionId = conversation.engineSessionId ?? undefined;
    }

    return { assistant, conversation, user, userMessage, request };
  }

  private async findReplyMessage(
    em: EntityManager,
    assistant: AskMessageRecord,
  ): Promise<AskMessageRecord | null> {
    if (assistant.replyToMessageId) {
      return (await em.findOne(AskMessage, {
        id: assistant.replyToMessageId,
      })) as unknown as AskMessageRecord | null;
    }
    const messages = (await em.find(
      AskMessage,
      {
        conversationId: assistant.conversationId,
        role: ROLE_USER,
      },
      { limit: 1, orderBy: { ordinal: 'DESC' } },
    )) as unknown as AskMessageRecord[];
    return messages[0] ?? null;
  }

  /**
   * Completed local pairs are safe context. Failed/queued/generating assistant
   * messages are deliberately excluded so a partial provider answer cannot
   * become hidden context for a later turn.
   */
  private async buildConversationContext(
    em: EntityManager,
    conversationId: string,
    currentAssistant: AskMessageRecord,
  ): Promise<string | undefined> {
    const rows = (await em.find(
      AskMessage,
      {
        conversationId,
        status: STATUS_COMPLETED,
        // The current user question is already appended as the final request
        // message below. Including it here would duplicate the prompt on every
        // follow-up turn.
        ordinal: { $lt: Number(currentAssistant.ordinal ?? 0) - 1 },
      },
      { limit: 40, orderBy: { ordinal: 'ASC' } },
    )) as unknown as AskMessageRecord[];
    if (rows.length === 0) return undefined;
    return `Earlier completed conversation turns:\n${rows
      .map(
        (row) =>
          `- ${row.role === ROLE_USER ? 'Q' : 'A'}: ${row.content ?? ''}`,
      )
      .join('\n')}`;
  }

  /** Retains the existing 30-day opted-in journal/life-event memory behavior. */
  private async buildMemoryContext(
    em: EntityManager,
    user: AskUserRecord,
  ): Promise<string | undefined> {
    if (!user.journalAiOptin) return undefined;
    const since = new Date(Date.now() - ASK_MEMORY_WINDOW_DAYS * MS_PER_DAY);
    const blocks: string[] = [];

    const journal = await em.find(
      JournalEntry,
      { userId: user.id, entryTimestamp: { $gte: since } },
      { limit: 10, orderBy: { entryTimestamp: 'DESC' } },
    );
    if (journal.length) {
      blocks.push(
        'Recent journal reflections:\n' +
          journal.map((row) => `- ${row.body}`).join('\n'),
      );
    }

    const sinceDate = since.toISOString().slice(0, 10);
    const lifeEvents = await em.find(
      LifeEvent,
      { userId: user.id, eventDate: { $gte: sinceDate } },
      { limit: 10, orderBy: { eventDate: 'DESC' } },
    );
    if (lifeEvents.length) {
      blocks.push(
        'Significant life events:\n' +
          lifeEvents.map((row) => `- ${row.description}`).join('\n'),
      );
    }

    return blocks.length
      ? `Context from the last ${ASK_MEMORY_WINDOW_DAYS} days:\n${blocks.join('\n\n')}`
      : undefined;
  }

  private async storeEngineSession(
    conversationId: string,
    assistantMessageId: string,
    engineSessionId: string,
    attemptCount: number,
  ): Promise<boolean> {
    if (!engineSessionId) return true;
    const em = this.contextEm();
    return em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        AskMessage,
        {
          id: assistantMessageId,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as AskMessageRecord | null;
      if (
        !assistant ||
        assistant.status !== STATUS_GENERATING ||
        assistant.attemptCount !== attemptCount
      ) {
        return false;
      }
      const conversation = (await tx.findOne(AskConversation, {
        id: conversationId,
      })) as unknown as AskConversationRecord | null;
      if (!conversation) return false;
      conversation.engineSessionId = engineSessionId;
      assistant.leaseUntil = new Date(Date.now() + ASK_GENERATION_LEASE_MS);
      await tx.flush();
      return true;
    });
  }

  private async appendTextDelta(
    assistantMessageId: string,
    content: string,
    attemptCount: number,
  ): Promise<boolean> {
    const em = this.contextEm();
    return em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        AskMessage,
        {
          id: assistantMessageId,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as AskMessageRecord | null;
      if (
        !assistant ||
        assistant.status !== STATUS_GENERATING ||
        assistant.attemptCount !== attemptCount
      ) {
        return false;
      }
      const conversation = (await tx.findOne(AskConversation, {
        id: assistant.conversationId,
      })) as unknown as AskConversationRecord | null;
      assistant.content = `${assistant.content ?? ''}${content}`;
      const now = new Date();
      assistant.leaseUntil = new Date(now.getTime() + ASK_GENERATION_LEASE_MS);
      if (conversation) conversation.lastMessageAt = now;
      this.appendEventInTransaction(tx, assistant, EVENT_TEXT_DELTA, {
        assistantMessageId,
        content,
      });
      await tx.flush();
      return true;
    });
  }

  private async complete(
    assistantMessageId: string,
    attemptCount: number,
  ): Promise<boolean> {
    const em = this.contextEm();
    return em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        AskMessage,
        {
          id: assistantMessageId,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as AskMessageRecord | null;
      if (!assistant) return false;
      if (assistant.status !== STATUS_GENERATING) {
        return assistant.status === STATUS_COMPLETED;
      }
      if (assistant.attemptCount !== attemptCount) return false;
      if (!assistant.content?.trim()) {
        throw new AskGenerationFailure('core-vedic returned empty done');
      }

      const now = new Date();
      assistant.status = STATUS_COMPLETED;
      assistant.completedAt = now;
      assistant.leaseUntil = null;
      this.appendEventInTransaction(tx, assistant, EVENT_DONE, {
        assistantMessageId,
        completedAt: now.toISOString(),
      });

      const userMessage = await this.findReplyMessage(tx, assistant);
      if (userMessage && userMessage.quotaState === QUOTA_RESERVED) {
        userMessage.quotaState = QUOTA_CONSUMED;
      }
      const conversation = (await tx.findOne(AskConversation, {
        id: assistant.conversationId,
      })) as unknown as AskConversationRecord | null;
      if (conversation) conversation.lastMessageAt = now;
      await tx.flush();
      return true;
    });
  }

  private async finalizeFailure(
    assistantMessageId: string,
    reason: unknown,
    expectedAttempt?: number,
  ): Promise<void> {
    this.logger?.warn?.(
      `ask-generate-reply: generation failed for ${assistantMessageId}: ${
        reason instanceof Error ? reason.message : String(reason)
      }`,
    );

    const em = this.contextEm();
    await em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        AskMessage,
        {
          id: assistantMessageId,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as AskMessageRecord | null;
      if (!assistant || assistant.status === STATUS_COMPLETED) return;
      if (assistant.status === STATUS_FAILED) return;
      if (
        expectedAttempt !== undefined &&
        assistant.attemptCount !== expectedAttempt
      ) {
        return;
      }

      const conversation = (await tx.findOne(AskConversation, {
        id: assistant.conversationId,
      })) as unknown as AskConversationRecord | null;
      if (!conversation)
        throw new Error('conversation missing while refunding');
      const user = (await tx.findOne(User, {
        id: conversation.userId,
      })) as AskUserRecord | null;
      if (!user) throw new Error('account missing while refunding');
      const userMessage = await this.findReplyMessage(tx, assistant);
      let refunded = false;

      // The quota API is intentionally looked up by capability. Newer quota
      // wiring provides refundByKey (idempotent across crashes); the fallback
      // keeps this service usable while that API is being rolled out.
      if (userMessage?.quotaState === QUOTA_RESERVED) {
        await this.refundQuota(tx, user, userMessage, assistant.id);
        userMessage.quotaState = QUOTA_REFUNDED;
        refunded = true;
      }

      const now = new Date();
      assistant.status = STATUS_FAILED;
      assistant.failureCode = AI_FAILURE_CODE;
      assistant.failedAt = now;
      assistant.leaseUntil = null;
      conversation.engineSessionId = null;
      conversation.lastMessageAt = now;
      this.appendEventInTransaction(tx, assistant, EVENT_ERROR, {
        assistantMessageId,
        code: AI_FAILURE_CODE,
        partial: Boolean(assistant.content),
        refunded,
      });
      await tx.flush();
    });
  }

  /**
   * QuotaService gained key-aware methods with the realtime Ask contract. The
   * capability fallback is deliberately narrow and can be removed once every
   * deployment has the new API; importantly, the message's RESERVED→REFUNDED
   * transition is guarded in the same transaction so a redelivery never calls
   * the refund twice.
   */
  private async refundQuota(
    tx: EntityManager,
    user: AskUserRecord,
    userMessage: AskMessageRecord,
    assistantMessageId: string,
  ): Promise<void> {
    const quota = this.quota as unknown as Record<string, unknown>;
    const userId = user.id;
    const createdAt =
      userMessage.createdAt instanceof Date
        ? userMessage.createdAt
        : new Date();
    const periodKey = (quota as { periodKey?: unknown }).periodKey;
    const quotaKey =
      typeof userMessage.quotaKey === 'string'
        ? userMessage.quotaKey
        : typeof periodKey === 'function'
          ? (periodKey as (...args: unknown[]) => string).call(
              this.quota,
              user.id,
              'ask-daily',
              createdAt,
              user.timezone ?? 'UTC',
            )
          : undefined;
    const refund = quota.refund;
    if (typeof refund === 'function' && quotaKey) {
      await (refund as (...args: unknown[]) => Promise<void>).call(
        this.quota,
        quotaKey,
        tx,
      );
      return;
    }
    const refundByKey = quota.refundByKey;
    if (typeof refundByKey === 'function' && quotaKey) {
      await (refundByKey as (...args: unknown[]) => Promise<void>).call(
        this.quota,
        {
          userId,
          taskType: 'ask-daily',
          quotaKey,
          idempotencyKey: assistantMessageId,
        },
        tx,
      );
      return;
    }
    const rollbackByKey = quota.rollbackByKey;
    if (typeof rollbackByKey === 'function' && quotaKey) {
      await (rollbackByKey as (...args: unknown[]) => Promise<void>).call(
        this.quota,
        { userId },
        'ask-daily',
        quotaKey,
        tx,
      );
      return;
    }

    const timezone = user.timezone ?? 'UTC';
    await this.quota.rollback({ userId }, 'ask-daily', createdAt, timezone);
  }

  private appendEventInTransaction(
    tx: EntityManager,
    assistant: AskMessageRecord,
    kind: AskStreamEventKind,
    payload: Record<string, unknown>,
  ): void {
    const sequence = Number(assistant.latestEventSequence ?? 0) + 1;
    assistant.latestEventSequence = sequence;
    const event = tx.create(
      AskStreamEvent,
      {
        assistantMessageId: assistant.id,
        sequence,
        kind,
        payload,
      },
      { partial: true },
    );
    tx.persist(event);
  }

  private contextEm(): EntityManager {
    const candidate = this.em as EntityManager & {
      fork?: () => EntityManager;
    };
    return candidate.fork ? candidate.fork() : candidate;
  }
}
