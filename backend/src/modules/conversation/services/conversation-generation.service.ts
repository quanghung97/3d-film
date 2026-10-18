import { Injectable, Optional } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { JyotishSessionNotFoundError } from 'public-vedic-sdk';
import type { ChatErrorCode, ChatEvent, ChatRequest } from 'public-vedic-sdk';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { QuotaService } from '@common/quota';
import { NotificationType } from '@common/enums';
import { NotificationService } from '@/modules/notifications/services/notification.service';

import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { LifeEvent } from '@/modules/rectification/entities/life-event.entity';
import { JournalEntry } from '@/modules/journal/entities/journal-entry.entity';
import { User } from '@/modules/users/entities/user.entity';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';

import {
  CONVERSATION_MEMORY_WINDOW_DAYS,
  CONVERSATION_RESPONSE_LENGTH,
  CONVERSATION_TRANSIT_ASTRO_NOTE_CONTEXT_MAX,
  CONVERSATION_TRANSIT_DESCRIPTION_CONTEXT_MAX,
} from '../constants';
import { Conversation } from '../entities/conversation.entity';
import { Message } from '../entities/message.entity';
import { StreamEvent } from '../entities/stream-event.entity';
import {
  MessageRole,
  MessageStatus,
  MessageQuotaState,
  StreamEventKind,
} from '../enums';
import type { ConversationTransit } from '../interfaces';

/** Wire type consumed by the generation job. */
export type ConversationGenerateReplyCommand = { assistantMessageId: string };

/**
 * Generation lease and retry policy. The SQS handler has a shorter timeout;
 * this lease is renewed after every durable write so a slow stream can keep
 * ownership without holding one database transaction open.
 */
export const CONVERSATION_GENERATION_LEASE_MS = 2 * 60 * 1000;
export const CONVERSATION_GENERATION_MAX_ATTEMPTS = 3;
export const CONVERSATION_GENERATION_BATCH_SIZE = 100;
export const CONVERSATION_DELTA_FLUSH_MS = 100;
export const CONVERSATION_DELTA_MAX_CHARS = 1024;
export const CONVERSATION_GENERATION_DISPATCH_DELAY_SECONDS = 5;
export const CONVERSATION_STREAM_EVENT_RETENTION_MS = 24 * 60 * 60 * 1000;

const STATUS_QUEUED = MessageStatus.QUEUED;
const STATUS_GENERATING = MessageStatus.GENERATING;
const STATUS_COMPLETED = MessageStatus.COMPLETED;
const STATUS_FAILED = MessageStatus.FAILED;
const ROLE_USER = MessageRole.USER;
const ROLE_ASSISTANT = MessageRole.ASSISTANT;
const QUOTA_RESERVED = MessageQuotaState.RESERVED;
const QUOTA_CONSUMED = MessageQuotaState.CONSUMED;
const QUOTA_REFUNDED = MessageQuotaState.REFUNDED;
const EVENT_STATUS = StreamEventKind.STATUS;
const EVENT_TEXT_DELTA = StreamEventKind.TEXT_DELTA;
const EVENT_DONE = StreamEventKind.DONE;
const EVENT_ERROR = StreamEventKind.ERROR;
const AI_FAILURE_CODE = 'AI-001';
const ENGINE_SESSION_NOT_FOUND: ChatErrorCode = 'SESSION_NOT_FOUND';
const MS_PER_DAY = 24 * 60 * 60 * 1000;

type MessageRecord = {
  id: string;
  conversationId: string;
  role?: MessageRole;
  ordinal?: number;
  content?: string | null;
  quote?: string | null;
  status?: MessageStatus;
  replyToMessageId?: string | null;
  quotaState?: MessageQuotaState | null;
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

type ConversationRecord = {
  id: string;
  userId: string;
  engineSessionId?: string | null;
  mode?: string | null;
  personaId?: string | null;
  language?: string | null;
  currentLatitude?: number | null;
  currentLongitude?: number | null;
  transitContext?: ConversationTransit | null;
  [key: string]: unknown;
};

type ConversationUserRecord = User & { [key: string]: unknown };

type GenerationClaim = {
  assistantMessageId: string;
  conversationId: string;
  replyToMessageId?: string | null;
  attemptCount: number;
};

type GenerationContext = {
  assistant: MessageRecord;
  conversation: ConversationRecord;
  user: ConversationUserRecord;
  userMessage: MessageRecord;
  request: ChatRequest;
};

/** Internal marker for an expected partner/account failure. */
class ConversationGenerationFailure extends Error {
  constructor(
    message: string,
    readonly code?: ChatErrorCode,
  ) {
    super(message);
    this.name = 'ConversationGenerationFailure';
  }
}

/**
 * Owns the durable bridge between a conversation assistant message and core-vedic.
 *
 * Every method that writes generation state uses a short transaction. In
 * particular, this service deliberately does not rely on `@SqsJob({ unique })`:
 * that wrapper keeps one transaction open for the whole handler and would hide
 * partial output from the resumable SSE reader.
 */
@Injectable()
export class ConversationGenerationService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedic: VedicGrpcClient,
    private readonly quota: QuotaService,
    private readonly notifications: NotificationService,
    @Optional()
    @InjectPinoLogger(ConversationGenerationService.name)
    private readonly logger?: PinoLogger,
  ) {}

  /**
   * Claim and generate one assistant message. Duplicate commands are a no-op
   * when the conditional queued→generating claim is lost to another worker.
   * Expected provider failures are finalized and returned successfully so SQS
   * does not replay a deliberately failed generation. Database/process errors
   * are allowed to throw, leaving the lease for reconciliation.
   */
  async generate(
    assistantMessageId: string,
    signal?: AbortSignal,
  ): Promise<void> {
    signal?.throwIfAborted();
    const claim = await this.claim(assistantMessageId, signal);
    if (!claim) return;

    let context: GenerationContext;
    try {
      context = await this.resolveContext(claim);
    } catch (error) {
      signal?.throwIfAborted();
      if (!(error instanceof ConversationGenerationFailure)) throw error;
      await this.finalizeFailure(
        assistantMessageId,
        error,
        claim.attemptCount,
        signal,
      );
      return;
    }

    // A stale engine session is recovered at most once per claimed generation.
    let recovered = false;
    for (;;) {
      try {
        signal?.throwIfAborted();
        const stream: AsyncIterable<ChatEvent> = signal
          ? this.vedic.chat(context.request, { signal })
          : this.vedic.chat(context.request);
        let terminal = false;
        for await (const event of this.batchTextDeltas(stream)) {
          signal?.throwIfAborted();
          if (event.kind === 'session_started') {
            const owned = await this.storeEngineSession(
              context.conversation.id,
              assistantMessageId,
              event.event.sessionId,
              claim.attemptCount,
              signal,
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
              signal,
            );
            if (!owned) return;
            continue;
          }

          if (event.kind === 'error') {
            throw new ConversationGenerationFailure(
              event.event.message || `core-vedic returned ${event.event.code}`,
              event.event.code,
            );
          }

          if (event.kind === 'done') {
            terminal = true;
            const completed = await this.complete(
              assistantMessageId,
              claim.attemptCount,
              signal,
            );
            if (!completed) return;
            break;
          }
        }

        // A stream that closes without a done event, or a done event with no
        // persisted text, is a provider failure and must be refunded.
        if (!terminal) {
          throw new ConversationGenerationFailure(
            'core-vedic stream ended without done',
          );
        }
        return;
      } catch (caught) {
        signal?.throwIfAborted();
        let error: unknown = caught;
        if (
          !recovered &&
          context.request.sessionId &&
          // Only the typed event code or the SDK's specific mapped class; never
          // a bare numeric NOT_FOUND or message text.
          ((error instanceof ConversationGenerationFailure &&
            error.code === ENGINE_SESSION_NOT_FOUND) ||
            error instanceof JyotishSessionNotFoundError)
        ) {
          recovered = true;
          const outcome = await this.clearStaleEngineSession(
            claim,
            context.request.sessionId,
            signal,
          );
          if (outcome === 'lost') return;
          if (outcome === 'cleared') {
            try {
              context = await this.resolveContext(claim);
              continue;
            } catch (resolveError) {
              if (!(resolveError instanceof ConversationGenerationFailure)) {
                throw resolveError;
              }
              error = resolveError;
            }
          }
        }
        await this.finalizeFailure(
          assistantMessageId,
          error,
          claim.attemptCount,
          signal,
        );
        return;
      }
    }
  }

  /** Bound replay/answer writes without delaying a short stream's terminal event. */
  private async *batchTextDeltas(
    stream: AsyncIterable<ChatEvent>,
  ): AsyncGenerator<ChatEvent> {
    const iterator = stream[Symbol.asyncIterator]();
    const tick = Symbol('flush');
    let pending = iterator.next();
    let content = '';
    let flushAt = 0;
    const delta = (text: string): ChatEvent => ({
      kind: 'text_delta',
      event: { content: text },
    });
    try {
      for (;;) {
        if (content && Date.now() >= flushAt) {
          yield delta(content);
          content = '';
          continue;
        }
        let timer: ReturnType<typeof setTimeout> | undefined;
        let next: IteratorResult<ChatEvent> | typeof tick;
        try {
          next = content
            ? await Promise.race([
                pending,
                new Promise<typeof tick>((resolve) => {
                  timer = setTimeout(
                    () => resolve(tick),
                    Math.max(0, flushAt - Date.now()),
                  );
                }),
              ])
            : await pending;
        } catch (error) {
          // Persist the tail before the outer loop emits a terminal failure.
          if (content) yield delta(content);
          throw error;
        } finally {
          if (timer) clearTimeout(timer);
        }
        if (next === tick) {
          yield delta(content);
          content = '';
          continue;
        }
        if (next.done) {
          if (content) yield delta(content);
          return;
        }
        const event = next.value;
        if (event.kind === 'reasoning_delta') {
          pending = iterator.next();
          continue;
        }
        if (event.kind === 'text_delta') {
          if (!content) flushAt = Date.now() + CONVERSATION_DELTA_FLUSH_MS;
          content += event.event.content;
          while (content.length >= CONVERSATION_DELTA_MAX_CHARS) {
            // Keep a UTF-16 pair together before encrypted UTF-8 persistence.
            const last = content.charCodeAt(CONVERSATION_DELTA_MAX_CHARS - 1);
            const end =
              last >= 0xd800 && last <= 0xdbff
                ? CONVERSATION_DELTA_MAX_CHARS - 1
                : CONVERSATION_DELTA_MAX_CHARS;
            yield delta(content.slice(0, end));
            content = content.slice(end);
            flushAt = Date.now() + CONVERSATION_DELTA_FLUSH_MS;
          }
        } else {
          if (content) {
            yield delta(content);
            content = '';
          }
          yield event;
        }
        pending = iterator.next();
      }
    } finally {
      // Also closes the RPC if ownership is lost while consuming a batch.
      await iterator.return?.();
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
        Message,
        { id: assistantMessageId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as MessageRecord | null;
      if (!assistant || assistant.status !== STATUS_GENERATING) {
        return 'ignored' as const;
      }
      if (assistant.leaseUntil && assistant.leaseUntil.getTime() > Date.now()) {
        return 'ignored' as const;
      }

      const hasPartial = Boolean(assistant.content);
      const attempts = Number(assistant.attemptCount ?? 0);
      if (!hasPartial && attempts < CONVERSATION_GENERATION_MAX_ATTEMPTS) {
        assistant.status = STATUS_QUEUED;
        assistant.leaseUntil = null;
        assistant.nextDispatchAt = new Date();
        this.appendEventInTransaction(tx, assistant, EVENT_STATUS, {
          status: STATUS_QUEUED,
        });
        await tx.flush();
        return 'requeued' as const;
      }
      expiredAttempt = attempts;
      return 'failed' as const;
    });

    if (result === 'failed') {
      await this.finalizeFailure(
        assistantMessageId,
        new ConversationGenerationFailure('generation lease expired'),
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
    signal?: AbortSignal,
  ): Promise<GenerationClaim | null> {
    const em = this.contextEm();
    return em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        Message,
        { id: assistantMessageId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as MessageRecord | null;
      if (!assistant) {
        this.logger?.warn?.(
          `conversation-generate-reply: assistant message ${assistantMessageId} not found`,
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
      assistant.leaseUntil = new Date(
        now.getTime() + CONVERSATION_GENERATION_LEASE_MS,
      );
      this.appendEventInTransaction(tx, assistant, EVENT_STATUS, {
        status: STATUS_GENERATING,
      });
      signal?.throwIfAborted();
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
    const assistant = (await em.findOne(Message, {
      id: claim.assistantMessageId,
    })) as unknown as MessageRecord | null;
    if (!assistant)
      throw new ConversationGenerationFailure('assistant message missing');

    const conversation = (await em.findOne(Conversation, {
      id: claim.conversationId,
    })) as unknown as ConversationRecord | null;
    if (!conversation) {
      throw new ConversationGenerationFailure('conversation missing');
    }

    const user = (await em.findOne(User, {
      id: conversation.userId,
    })) as ConversationUserRecord | null;
    if (!user) throw new ConversationGenerationFailure('account missing');

    const userMessage = await this.findReplyMessage(em, assistant);
    if (!userMessage)
      throw new ConversationGenerationFailure('user message missing');

    const isFirstTurn = !conversation.engineSessionId;
    const birth = isFirstTurn
      ? await em.findOne(BirthData, { ownerUserId: conversation.userId })
      : null;
    if (isFirstTurn && (!birth?.customerId || !birth.chartId)) {
      throw new ConversationGenerationFailure('customer chart missing');
    }

    const localContext = await this.buildConversationContext(
      em,
      conversation.id,
      assistant,
    );
    const memory = await this.buildMemoryContext(em, user);
    // The quote frames only the question it was sent with, so it goes last.
    const prefix = [
      memory,
      this.buildTransitContext(conversation.transitContext),
      localContext,
      this.buildQuoteContext(userMessage.quote),
    ]
      .filter(Boolean)
      .join('\n\n');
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
    const responseLength =
      CONVERSATION_RESPONSE_LENGTH[user.preferredInterpretationLength];
    if (responseLength) request.responseLength = responseLength;

    if (isFirstTurn) {
      request.customerId = birth!.customerId;
      request.chartId = birth!.chartId;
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
    assistant: MessageRecord,
  ): Promise<MessageRecord | null> {
    if (assistant.replyToMessageId) {
      return (await em.findOne(Message, {
        id: assistant.replyToMessageId,
      })) as unknown as MessageRecord | null;
    }
    const messages = (await em.find(
      Message,
      {
        conversationId: assistant.conversationId,
        role: ROLE_USER,
      },
      { limit: 1, orderBy: { ordinal: 'DESC' } },
    )) as unknown as MessageRecord[];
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
    currentAssistant: MessageRecord,
  ): Promise<string | undefined> {
    const rows = (await em.find(
      Message,
      {
        conversationId,
        status: STATUS_COMPLETED,
        // The current user question is already appended as the final request
        // message below. Including it here would duplicate the prompt on every
        // follow-up turn.
        ordinal: { $lt: Number(currentAssistant.ordinal ?? 0) - 1 },
      },
      { limit: 40, orderBy: { ordinal: 'ASC' } },
    )) as unknown as MessageRecord[];
    if (rows.length === 0) return undefined;
    return `Earlier completed conversation turns:\n${rows
      .map((row) => {
        const quoted = row.quote ? ` (quoting "${row.quote}")` : '';
        return `- ${row.role === ROLE_USER ? 'Q' : 'A'}${quoted}: ${row.content ?? ''}`;
      })
      .join('\n')}`;
  }

  /** Every turn of a conversation asked from a transit keeps the transit. */
  private buildTransitContext(
    transit: ConversationTransit | null | undefined,
  ): string | undefined {
    if (!transit) return undefined;
    const lines = [
      'This conversation was started from a transit:',
      `- Title: ${transit.title}`,
      `- Planet: ${transit.planet}`,
      `- Occurs at: ${transit.occursAt}`,
    ];
    if (transit.entryAt || transit.exitAt) {
      lines.push(
        `- Window: ${`${transit.entryAt ?? ''} → ${transit.exitAt ?? ''}`.trim()}`,
      );
    }
    const reading = transit.description?.trim();
    if (reading) {
      lines.push(
        `- Reading: ${this.cutByCodePoint(reading, CONVERSATION_TRANSIT_DESCRIPTION_CONTEXT_MAX)}`,
      );
    }
    const note = transit.astroNote?.trim();
    if (note) {
      lines.push(
        `- Astrological note: ${this.cutByCodePoint(note, CONVERSATION_TRANSIT_ASTRO_NOTE_CONTEXT_MAX)}`,
      );
    }
    return lines.join('\n');
  }

  /** Cut by code point: a split surrogate pair is invalid UTF-8 on gRPC. */
  private cutByCodePoint(text: string, max: number): string {
    const chars = Array.from(text);
    return chars.length <= max ? text : `${chars.slice(0, max - 1).join('')}…`;
  }

  private buildQuoteContext(
    quote: string | null | undefined,
  ): string | undefined {
    return quote
      ? `The question below is about this passage the user quoted:\n"${quote}"`
      : undefined;
  }

  /** Retains the existing 30-day opted-in journal/life-event memory behavior. */
  private async buildMemoryContext(
    em: EntityManager,
    user: ConversationUserRecord,
  ): Promise<string | undefined> {
    if (!user.journalAiOptin) return undefined;
    const since = new Date(
      Date.now() - CONVERSATION_MEMORY_WINDOW_DAYS * MS_PER_DAY,
    );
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
      ? `Context from the last ${CONVERSATION_MEMORY_WINDOW_DAYS} days:\n${blocks.join('\n\n')}`
      : undefined;
  }

  /**
   * Compare-and-clear the stale engine session under the current attempt
   * fence. Refuses once reply text exists (a replay would duplicate it).
   */
  private async clearStaleEngineSession(
    claim: GenerationClaim,
    staleSessionId: string,
    signal?: AbortSignal,
  ): Promise<'cleared' | 'lost' | 'skipped'> {
    const em = this.contextEm();
    return em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        Message,
        { id: claim.assistantMessageId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as MessageRecord | null;
      if (
        !assistant ||
        assistant.status !== STATUS_GENERATING ||
        assistant.attemptCount !== claim.attemptCount
      ) {
        return 'lost' as const;
      }
      if (assistant.content) return 'skipped' as const;
      const conversation = (await tx.findOne(Conversation, {
        id: claim.conversationId,
      })) as unknown as ConversationRecord | null;
      if (!conversation) return 'skipped' as const;
      // Strict compare-and-clear: any other id (newer or already null) is not
      // the stale one, so a first-turn retry is not guaranteed safe.
      if (conversation.engineSessionId !== staleSessionId) {
        return 'lost' as const;
      }
      conversation.engineSessionId = null;
      assistant.leaseUntil = new Date(
        Date.now() + CONVERSATION_GENERATION_LEASE_MS,
      );
      signal?.throwIfAborted();
      await tx.flush();
      return 'cleared' as const;
    });
  }

  private async storeEngineSession(
    conversationId: string,
    assistantMessageId: string,
    engineSessionId: string,
    attemptCount: number,
    signal?: AbortSignal,
  ): Promise<boolean> {
    if (!engineSessionId) return true;
    const em = this.contextEm();
    return em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        Message,
        {
          id: assistantMessageId,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as MessageRecord | null;
      if (
        !assistant ||
        assistant.status !== STATUS_GENERATING ||
        assistant.attemptCount !== attemptCount
      ) {
        return false;
      }
      const conversation = (await tx.findOne(Conversation, {
        id: conversationId,
      })) as unknown as ConversationRecord | null;
      if (!conversation) return false;
      conversation.engineSessionId = engineSessionId;
      assistant.leaseUntil = new Date(
        Date.now() + CONVERSATION_GENERATION_LEASE_MS,
      );
      signal?.throwIfAborted();
      await tx.flush();
      return true;
    });
  }

  private async appendTextDelta(
    assistantMessageId: string,
    content: string,
    attemptCount: number,
    signal?: AbortSignal,
  ): Promise<boolean> {
    const em = this.contextEm();
    return em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        Message,
        {
          id: assistantMessageId,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as MessageRecord | null;
      if (
        !assistant ||
        assistant.status !== STATUS_GENERATING ||
        assistant.attemptCount !== attemptCount
      ) {
        return false;
      }
      const conversation = (await tx.findOne(Conversation, {
        id: assistant.conversationId,
      })) as unknown as ConversationRecord | null;
      assistant.content = `${assistant.content ?? ''}${content}`;
      const now = new Date();
      assistant.leaseUntil = new Date(
        now.getTime() + CONVERSATION_GENERATION_LEASE_MS,
      );
      if (conversation) conversation.lastMessageAt = now;
      this.appendEventInTransaction(tx, assistant, EVENT_TEXT_DELTA, {
        assistantMessageId,
        content,
      });
      signal?.throwIfAborted();
      await tx.flush();
      return true;
    });
  }

  private async complete(
    assistantMessageId: string,
    attemptCount: number,
    signal?: AbortSignal,
  ): Promise<boolean> {
    const em = this.contextEm();
    let notificationId: string | null = null;
    const completed = await em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        Message,
        {
          id: assistantMessageId,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as MessageRecord | null;
      if (!assistant) return false;
      if (assistant.status !== STATUS_GENERATING) {
        return assistant.status === STATUS_COMPLETED;
      }
      if (assistant.attemptCount !== attemptCount) return false;
      if (!assistant.content?.trim()) {
        throw new ConversationGenerationFailure(
          'core-vedic returned empty done',
        );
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
      const conversation = (await tx.findOne(Conversation, {
        id: assistant.conversationId,
      })) as unknown as ConversationRecord | null;
      if (conversation) {
        conversation.lastMessageAt = now;
        notificationId = await this.notifications.recordIntent(
          tx,
          conversation.userId,
          {
            dedupKey: `ask-answered:${assistantMessageId}`,
            dueAt: now,
            payload: {
              userId: conversation.userId,
              type: NotificationType.ASK_ANSWERED,
              titleKey: 'notifications.ask-answered.title',
              bodyKey: 'notifications.ask-answered.body',
              data: {
                action: {
                  version: 1,
                  type: 'letters',
                  conversationId: conversation.id,
                },
              },
            },
          },
        );
      }
      signal?.throwIfAborted();
      await tx.flush();
      return true;
    });
    if (notificationId) {
      try {
        await this.notifications.dispatchPending([notificationId]);
      } catch (error) {
        // The completed reply and its intent already committed; the sweep retries.
        this.logger?.warn?.(
          { err: error, notificationId },
          'Ask notification dispatch failed',
        );
      }
    }
    return completed;
  }

  private async finalizeFailure(
    assistantMessageId: string,
    reason: unknown,
    expectedAttempt?: number,
    signal?: AbortSignal,
  ): Promise<void> {
    this.logger?.warn?.(
      `conversation-generate-reply: generation failed for ${assistantMessageId}: ${
        reason instanceof Error ? reason.message : String(reason)
      }`,
    );

    const em = this.contextEm();
    await em.transactional(async (tx) => {
      const assistant = (await tx.findOne(
        Message,
        {
          id: assistantMessageId,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      )) as unknown as MessageRecord | null;
      if (!assistant || assistant.status === STATUS_COMPLETED) return;
      if (assistant.status === STATUS_FAILED) return;
      if (
        expectedAttempt !== undefined &&
        (assistant.attemptCount !== expectedAttempt ||
          assistant.status !== STATUS_GENERATING)
      ) {
        return;
      }

      const conversation = (await tx.findOne(Conversation, {
        id: assistant.conversationId,
      })) as unknown as ConversationRecord | null;
      const user = conversation
        ? ((await tx.findOne(User, {
            id: conversation.userId,
          })) as ConversationUserRecord | null)
        : null;

      // A missing conversation/account during refund is terminal, not
      // retryable: there is no one to refund. Marking the message FAILED
      // here (instead of throwing) keeps this inside generate()'s catch so
      // the SQS message is acked rather than redriven into worker_failed_jobs.
      if (!conversation || !user) {
        this.logger?.error?.(
          `conversation-generate-reply: ${
            conversation ? 'account' : 'conversation'
          } missing while refunding for ${assistantMessageId}; failing without refund`,
        );
        const now = new Date();
        assistant.status = STATUS_FAILED;
        assistant.failureCode = AI_FAILURE_CODE;
        assistant.failedAt = now;
        assistant.leaseUntil = null;
        if (conversation) {
          conversation.engineSessionId = null;
          conversation.lastMessageAt = now;
        }
        this.appendEventInTransaction(tx, assistant, EVENT_ERROR, {
          assistantMessageId,
          code: AI_FAILURE_CODE,
          partial: Boolean(assistant.content),
          refunded: false,
        });
        signal?.throwIfAborted();
        await tx.flush();
        return;
      }
      const userMessage = await this.findReplyMessage(tx, assistant);
      let refunded = false;

      // The quota API is intentionally looked up by capability. Newer quota
      // wiring provides refundByKey (idempotent across crashes); the fallback
      // keeps this service usable while that API is being rolled out.
      if (userMessage?.quotaState === QUOTA_RESERVED) {
        signal?.throwIfAborted();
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
      signal?.throwIfAborted();
      await tx.flush();
    });
  }

  /**
   * QuotaService gained key-aware methods with the realtime Conversation contract. The
   * capability fallback is deliberately narrow and can be removed once every
   * deployment has the new API; importantly, the message's RESERVED→REFUNDED
   * transition is guarded in the same transaction so a redelivery never calls
   * the refund twice.
   */
  private async refundQuota(
    tx: EntityManager,
    user: ConversationUserRecord,
    userMessage: MessageRecord,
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
              'conversation-daily',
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
          taskType: 'conversation-daily',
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
        'conversation-daily',
        quotaKey,
        tx,
      );
      return;
    }

    const timezone = user.timezone ?? 'UTC';
    await this.quota.rollback(
      { userId },
      'conversation-daily',
      createdAt,
      timezone,
    );
  }

  private appendEventInTransaction(
    tx: EntityManager,
    assistant: MessageRecord,
    kind: StreamEventKind,
    payload: Record<string, unknown>,
  ): void {
    const sequence = Number(assistant.latestEventSequence ?? 0) + 1;
    assistant.latestEventSequence = sequence;
    const event = tx.create(
      StreamEvent,
      {
        assistantMessageId: assistant.id,
        sequence,
        kind,
        content:
          kind === EVENT_TEXT_DELTA && typeof payload.content === 'string'
            ? payload.content
            : undefined,
        payload:
          kind === EVENT_TEXT_DELTA
            ? Object.fromEntries(
                Object.entries(payload).filter(([key]) => key !== 'content'),
              )
            : payload,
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
