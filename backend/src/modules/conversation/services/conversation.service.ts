import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { EntityManager, LockMode, sql } from '@mikro-orm/postgresql';
import { randomUUID } from 'node:crypto';

import { EncryptedType } from '@common/database/encrypted.type';
import { CursorMeta, PaginatedResponseDto } from '@common/dto';
import { AppException } from '@common/exceptions';
import { paginateByCursor } from '@common/helpers';
import { QuotaService } from '@common/quota';
import { JobDispatcher } from '@common/sqs/services';
import { advisoryLockKeys } from '@common/sqs/helpers';

import { User } from '@/modules/users/entities/user.entity';
import { InterpretationStyle } from '@/modules/onboarding/enums';

import {
  CONVERSATIONS_LIST_WINDOW_MS,
  CONVERSATION_TITLE_MAX,
  CONVERSATION_MESSAGE_PREVIEW_MAX,
} from '../constants';
import { Conversation, Message, MessageReport, StreamEvent } from '../entities';
import {
  MessageRole,
  MessageStatus,
  MessageQuotaState,
  StreamEventKind,
  ConversationPersonaId,
} from '../enums';
import {
  ConversationDetailDto,
  ConversationSummaryDto,
  ConversationUnreadStatusDto,
  MessageDto,
  MessageReportDto,
  ConversationDetailQueryDto,
  CreateConversationDto,
  CreateMessageDto,
  ListConversationsQueryDto,
  ReportMessageDto,
  SendMessageResultDto,
} from '../dto';

type LatestMessageRow = {
  conversationId: string;
  userContent: string;
  assistantContent: string | null;
  assistantStatus: MessageStatus | null;
  assistantCompletedAt: Date | null;
};

/**
 * API-facing conversation facade. It owns durable command/read state and
 * hands model execution to the SQS worker. The worker is intentionally not
 * awaited here: an accepted message must remain valid without an SSE client.
 */
@Injectable()
export class ConversationService {
  private readonly logger = new Logger(ConversationService.name);
  private readonly encrypted = new EncryptedType();

  private previewFor(content: string): string {
    const compact = content.trim().replace(/\s+/g, ' ');

    if (compact.length <= CONVERSATION_MESSAGE_PREVIEW_MAX) {
      return compact;
    }

    const truncated =
      compact.slice(0, CONVERSATION_MESSAGE_PREVIEW_MAX - 1).trimEnd() + '…';

    return this.closeOpenMarkdown(truncated);
  }

  private closeOpenMarkdown(content: string): string {
    let result = content;

    // Close unmatched bold marker: **
    const boldMarkers = result.match(/\*\*/g)?.length ?? 0;
    if (boldMarkers % 2 !== 0) {
      result += '**';
    }

    return result;
  }

  constructor(
    private readonly em: EntityManager,
    private readonly quota: QuotaService,
    private readonly jobs: JobDispatcher,
  ) {}

  async createConversation(
    userId: string,
    dto: CreateConversationDto,
  ): Promise<SendMessageResultDto> {
    const outcome = await this.em.transactional(async (tx) => {
      await this.lockFirstMessage(tx, userId, dto.clientMessageId);
      const existing = await tx.findOne(Conversation, {
        userId,
        initialClientMessageId: dto.clientMessageId,
      });
      if (existing) {
        return {
          result: await this.acceptedExisting(
            tx,
            existing,
            dto.clientMessageId,
          ),
          dispatch: false,
        };
      }

      const user = await tx.findOne(User, { id: userId });
      if (!user) throw new NotFoundException(`User ${userId} not found`);

      const now = new Date();
      const quotaKey = await this.quota.reserve(
        { userId },
        'conversation-daily',
        tx,
        now,
        user.timezone,
      );

      const conversationId = randomUUID();
      const userMessageId = randomUUID();
      const assistantMessageId = randomUUID();
      const conversation = tx.create(
        Conversation,
        {
          id: conversationId,
          userId,
          mode: dto.mode,
          personaId: dto.readingVoice
            ? this.personaIdFor(dto.readingVoice)
            : user.conversationPersonaId,
          language: dto.language,
          currentLatitude: dto.currentLatitude ?? null,
          currentLongitude: dto.currentLongitude ?? null,
          title: this.titleFor(dto.message),
          lastMessageAt: now,
          nextOrdinal: 3,
          initialClientMessageId: dto.clientMessageId,
          transitContext: dto.transit,
        },
        { partial: true },
      );
      const userMessage = tx.create(
        Message,
        {
          id: userMessageId,
          conversationId,
          role: MessageRole.USER,
          ordinal: 1,
          content: dto.message,
          quote: dto.quote,
          status: MessageStatus.COMPLETED,
          clientMessageId: dto.clientMessageId,
          quotaState: MessageQuotaState.RESERVED,
          quotaKey,
          latestEventSequence: 0,
          completedAt: now,
        },
        { partial: true },
      );
      const assistantMessage = tx.create(
        Message,
        {
          id: assistantMessageId,
          conversationId,
          role: MessageRole.ASSISTANT,
          ordinal: 2,
          content: '',
          status: MessageStatus.QUEUED,
          replyToMessageId: userMessageId,
          latestEventSequence: 1,
          nextDispatchAt: now,
        },
        { partial: true },
      );
      const queued = tx.create(
        StreamEvent,
        {
          id: randomUUID(),
          assistantMessageId,
          sequence: 1,
          kind: StreamEventKind.STATUS,
          payload: { status: MessageStatus.QUEUED },
        },
        { partial: true },
      );
      tx.persist(conversation);
      tx.persist(userMessage);
      tx.persist(assistantMessage);
      tx.persist(queued);
      await tx.flush();

      return {
        result: this.acceptedResult(
          conversationId,
          userMessageId,
          assistantMessageId,
          assistantMessage.status,
          assistantMessage.latestEventSequence,
        ),
        dispatch: true,
      };
    });

    if (outcome.dispatch) {
      await this.dispatchGeneration(outcome.result.assistantMessageId);
    }
    return outcome.result;
  }

  private personaIdFor(style: InterpretationStyle): ConversationPersonaId {
    switch (style) {
      case InterpretationStyle.DIGITAL_SOULMATE:
        return ConversationPersonaId.DIGITAL_SOULMATE;
      case InterpretationStyle.BEGINNER_FRIENDLY:
        return ConversationPersonaId.BEGINNER_FRIENDLY;
      case InterpretationStyle.POETIC_STORYTELLER:
        return ConversationPersonaId.POETIC_STORYTELLER;
      case InterpretationStyle.CLASSIC_JYOTISHI:
        return ConversationPersonaId.CLASSICAL_JYOTISHI;
      case InterpretationStyle.PRACTICAL_COACH:
        return ConversationPersonaId.PRACTICAL_COACH;
      case InterpretationStyle.WARM_FRIEND:
        return ConversationPersonaId.WARM_FRIEND;
    }
  }

  async sendMessage(
    userId: string,
    conversationId: string,
    dto: CreateMessageDto,
  ): Promise<SendMessageResultDto> {
    const outcome = await this.em.transactional(async (tx) => {
      const conversation = await tx.findOne(
        Conversation,
        { id: conversationId, userId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );
      if (!conversation) {
        throw new NotFoundException(`Conversation ${conversationId} not found`);
      }

      const duplicate = await tx.findOne(Message, {
        conversationId,
        clientMessageId: dto.clientMessageId,
      });
      if (duplicate) {
        return {
          result: await this.acceptedForUserMessage(
            tx,
            conversationId,
            duplicate,
          ),
          dispatch: false,
        };
      }

      const active = await tx.findOne(Message, {
        conversationId,
        role: MessageRole.ASSISTANT,
        status: { $in: [MessageStatus.QUEUED, MessageStatus.GENERATING] },
      });
      if (active) throw new AppException('RES-002', 409);

      const user = await tx.findOne(User, { id: userId });
      if (!user) throw new NotFoundException(`User ${userId} not found`);

      const now = new Date();
      const quotaKey = await this.quota.reserve(
        { userId },
        'conversation-daily',
        tx,
        now,
        user.timezone,
      );
      const userMessageId = randomUUID();
      const assistantMessageId = randomUUID();
      const userMessage = tx.create(
        Message,
        {
          id: userMessageId,
          conversationId,
          role: MessageRole.USER,
          ordinal: conversation.nextOrdinal,
          content: dto.message,
          status: MessageStatus.COMPLETED,
          clientMessageId: dto.clientMessageId,
          quotaState: MessageQuotaState.RESERVED,
          quotaKey,
          latestEventSequence: 0,
          completedAt: now,
        },
        { partial: true },
      );
      const assistantMessage = tx.create(
        Message,
        {
          id: assistantMessageId,
          conversationId,
          role: MessageRole.ASSISTANT,
          ordinal: conversation.nextOrdinal + 1,
          content: '',
          status: MessageStatus.QUEUED,
          replyToMessageId: userMessageId,
          latestEventSequence: 1,
          nextDispatchAt: now,
        },
        { partial: true },
      );
      const queued = tx.create(
        StreamEvent,
        {
          id: randomUUID(),
          assistantMessageId,
          sequence: 1,
          kind: StreamEventKind.STATUS,
          payload: { status: MessageStatus.QUEUED },
        },
        { partial: true },
      );
      conversation.nextOrdinal += 2;
      conversation.lastMessageAt = now;
      tx.persist(userMessage);
      tx.persist(assistantMessage);
      tx.persist(queued);
      await tx.flush();

      return {
        result: this.acceptedResult(
          conversationId,
          userMessageId,
          assistantMessageId,
          assistantMessage.status,
          assistantMessage.latestEventSequence,
        ),
        dispatch: true,
      };
    });

    if (outcome.dispatch) {
      await this.dispatchGeneration(outcome.result.assistantMessageId);
    }
    return outcome.result;
  }

  async listConversations(
    userId: string,
    query: ListConversationsQueryDto,
  ): Promise<PaginatedResponseDto<ConversationSummaryDto>> {
    const since = new Date(Date.now() - CONVERSATIONS_LIST_WINDOW_MS);
    const page = await paginateByCursor(
      this.em,
      Conversation,
      {
        userId,
        lastMessageAt: { $gte: since },
      },
      query,
      {
        // Ordering matches the filter and the covering index
        // (userId, lastMessageAt DESC, id DESC), so a conversation that just
        // received a reply surfaces at the top instead of staying wherever it
        // was created.
        orderBy: {
          lastMessageAt: 'DESC',
          id: 'DESC',
        },
      },
    );
    const latest = await this.latestMessages(page.data.map((row) => row.id));

    return new PaginatedResponseDto(
      page.data.map((conversation) => {
        const message = latest.get(conversation.id);

        const status = message?.assistantStatus ?? MessageStatus.QUEUED;

        const preview =
          message?.assistantStatus === MessageStatus.COMPLETED &&
          message.assistantContent
            ? message.assistantContent
            : message?.userContent || conversation.title;

        const hasUnreadReply =
          message?.assistantStatus === MessageStatus.COMPLETED &&
          (!conversation.lastReadAt ||
            (!!message.assistantCompletedAt &&
              message.assistantCompletedAt > conversation.lastReadAt));

        return ConversationSummaryDto.fromEntity(conversation, {
          latestMessagePreview: this.previewFor(preview),
          latestGenerationStatus: status,
          hasUnreadReply,
        });
      }),
      page.meta,
    );
  }

  async getUnreadStatus(userId: string): Promise<ConversationUnreadStatusDto> {
    const since = new Date(Date.now() - CONVERSATIONS_LIST_WINDOW_MS);
    // Match latestMessages: latest USER ordinal, including soft-deleted message
    // rows (that existing raw list query does not apply message filters).
    const latestUser = this.em
      .createQueryBuilder(Message, 'u')
      .select('u.id')
      .where({ conversationId: sql.ref('c.id'), role: MessageRole.USER })
      .orderBy({ ordinal: 'DESC' })
      .limit(1);
    const unreadReply = this.em
      .createQueryBuilder(Message, 'a')
      .select('a.conversationId')
      .where({
        conversationId: sql.ref('c.id'),
        replyToMessageId: { $in: latestUser },
        role: MessageRole.ASSISTANT,
        status: MessageStatus.COMPLETED,
        $or: [
          { [sql.ref('c.last_read_at')]: null },
          { completedAt: { $gt: sql.ref('c.last_read_at') } },
        ],
      });
    const query = this.em
      .createQueryBuilder(Conversation, 'c')
      .select('c.id')
      .where({
        userId,
        lastMessageAt: { $gte: since },
        id: { $in: unreadReply },
      })
      .limit(1);
    // QueryBuilder does not automatically apply the list's inherited filter.
    await query.applyFilters();
    const row = await query.execute<{ id: string } | undefined>('get');
    return { hasUnreadReply: !!row };
  }

  async getConversation(
    userId: string,
    conversationId: string,
    query: ConversationDetailQueryDto,
  ): Promise<ConversationDetailDto> {
    const conversation = await this.em.findOne(Conversation, {
      id: conversationId,
      userId,
    });
    if (!conversation) {
      throw new NotFoundException(`Conversation ${conversationId} not found`);
    }
    // A failed generation stays persisted for SSE replay, reporting, audit and
    // the exactly-once quota refund, but it is not history: the client shows a
    // retry affordance for the unanswered question instead.
    const page = await paginateByCursor(
      this.em,
      Message,
      {
        conversationId,
        $or: [
          { role: { $ne: MessageRole.ASSISTANT } },
          { status: { $ne: MessageStatus.FAILED } },
        ],
      },
      query,
      { orderBy: { ordinal: 'DESC', id: 'DESC' } },
    );
    return ConversationDetailDto.fromEntity(
      conversation,
      page.data.reverse().map((message) => MessageDto.fromEntity(message)),
      page.meta as CursorMeta,
    );
  }

  /**
   * Without `assistantMessageId` (legacy) the whole conversation is marked
   * read now. With it, the marker only advances to that completed answer's
   * persisted `completedAt`, in one conditional UPDATE, so a delayed or
   * duplicate ack can neither regress it nor swallow a later unseen answer.
   */
  async markRead(
    userId: string,
    conversationId: string,
    assistantMessageId?: string,
  ): Promise<void> {
    const conversation = await this.em.findOne(Conversation, {
      id: conversationId,
      userId,
    });
    if (!conversation) {
      throw new NotFoundException(`Conversation ${conversationId} not found`);
    }
    if (!assistantMessageId) {
      conversation.lastReadAt = new Date();
      await this.em.flush();
      return;
    }

    const assistant = await this.em.findOne(Message, {
      id: assistantMessageId,
      conversationId,
      role: MessageRole.ASSISTANT,
    });
    if (!assistant) {
      throw new NotFoundException(`Message ${assistantMessageId} not found`);
    }
    if (
      assistant.status !== MessageStatus.COMPLETED ||
      !assistant.completedAt
    ) {
      throw new AppException('RES-002', 409);
    }
    const completedAt = assistant.completedAt;
    // Zero rows updated means the marker is already at/after this answer:
    // an idempotent success, not an error.
    await this.em.nativeUpdate(
      Conversation,
      {
        id: conversationId,
        userId,
        $or: [{ lastReadAt: null }, { lastReadAt: { $lt: completedAt } }],
      },
      { lastReadAt: completedAt },
    );
  }

  /**
   * Re-run a failed generation on its existing assistant row.
   *
   * Resubmitting the question cannot do this: the same `clientMessageId` is
   * treated as a duplicate and returns the failed row without dispatching,
   * while a new one would persist the question twice. Reviving the row keeps
   * one user message per turn and keeps the durable event stream continuous.
   */
  async retryGeneration(
    userId: string,
    conversationId: string,
    userMessageId: string,
  ): Promise<SendMessageResultDto> {
    const result = await this.em.transactional(async (tx) => {
      // Keyed by the USER message: its failed assistant reply is withheld from
      // the detail payload, so the client never learns that assistant's id.
      const userMessage = await tx.findOne(Message, {
        id: userMessageId,
        conversationId,
        role: MessageRole.USER,
      });
      if (!userMessage) {
        throw new NotFoundException(`Conversation message not found`);
      }
      const conversation = await tx.findOne(Conversation, {
        id: conversationId,
        userId,
      });
      if (!conversation) {
        throw new NotFoundException(`Conversation message not found`);
      }
      const assistant = await tx.findOne(
        Message,
        {
          conversationId,
          replyToMessageId: userMessage.id,
          role: MessageRole.ASSISTANT,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );
      if (!assistant) {
        throw new NotFoundException(`Conversation message not found`);
      }
      if (assistant.status !== MessageStatus.FAILED) {
        throw new AppException('RES-002', 409);
      }

      const user = await tx.findOne(User, { id: userId });
      if (!user) throw new NotFoundException(`User ${userId} not found`);

      const now = new Date();
      // The failure refunded the paired reservation, so a retry takes a fresh
      // slot. Without it a second failure would refund a slot never reserved.
      if (
        userMessage &&
        userMessage.quotaState === MessageQuotaState.REFUNDED
      ) {
        userMessage.quotaKey = await this.quota.reserve(
          { userId },
          'conversation-daily',
          tx,
          now,
          user.timezone,
        );
        userMessage.quotaState = MessageQuotaState.RESERVED;
      }

      // `latestEventSequence` is deliberately preserved: stream_events has a
      // UNIQUE (assistant_message_id, sequence), and the client resubscribes
      // with this value as its `after` watermark.
      assistant.status = MessageStatus.QUEUED;
      // Drop the failed attempt's partial text so the new answer is not appended to it.
      assistant.content = '';
      // A failed first turn must restart Core with the full chart/location context.
      if (userMessage.ordinal === 1) conversation.engineSessionId = undefined;
      assistant.attemptCount = 0;
      assistant.failureCode = undefined;
      assistant.failedAt = undefined;
      assistant.leaseUntil = undefined;
      assistant.nextDispatchAt = now;
      conversation.lastMessageAt = now;
      await tx.flush();

      return this.acceptedResult(
        conversationId,
        userMessage.id,
        assistant.id,
        assistant.status,
        assistant.latestEventSequence,
      );
    });

    await this.dispatchGeneration(result.assistantMessageId);
    return result;
  }

  async report(
    userId: string,
    assistantMessageId: string,
    dto: ReportMessageDto,
  ): Promise<MessageReportDto> {
    return this.em.transactional(async (tx) => {
      const assistant = await tx.findOne(Message, {
        id: assistantMessageId,
        role: MessageRole.ASSISTANT,
      });
      if (!assistant)
        throw new NotFoundException(`Conversation message not found`);
      const conversation = await tx.findOne(Conversation, {
        id: assistant.conversationId,
        userId,
      });
      if (!conversation)
        throw new NotFoundException(`Conversation message not found`);
      if (
        assistant.status !== MessageStatus.COMPLETED &&
        assistant.status !== MessageStatus.FAILED
      ) {
        throw new AppException('RES-002', 409);
      }
      const report = tx.create(
        MessageReport,
        { assistantMessageId, reason: dto.reason },
        { partial: true },
      );
      tx.persist(report);
      await tx.flush();
      return {
        id: report.id,
        assistantMessageId: report.assistantMessageId,
        reason: report.reason,
        createdAt: report.createdAt,
      };
    });
  }

  private async acceptedExisting(
    tx: EntityManager,
    conversation: Conversation,
    clientMessageId: string,
  ): Promise<SendMessageResultDto> {
    const userMessage = await tx.findOne(Message, {
      conversationId: conversation.id,
      clientMessageId,
    });
    if (!userMessage) {
      throw new NotFoundException(`Conversation message not found`);
    }
    return this.acceptedForUserMessage(tx, conversation.id, userMessage);
  }

  private async acceptedForUserMessage(
    tx: EntityManager,
    conversationId: string,
    userMessage: Message,
  ): Promise<SendMessageResultDto> {
    const assistant = await tx.findOne(Message, {
      conversationId,
      replyToMessageId: userMessage.id,
      role: MessageRole.ASSISTANT,
    });
    if (!assistant)
      throw new NotFoundException(`Conversation assistant message not found`);
    return this.acceptedResult(
      conversationId,
      userMessage.id,
      assistant.id,
      assistant.status,
      assistant.latestEventSequence,
    );
  }

  private acceptedResult(
    conversationId: string,
    userMessageId: string,
    assistantMessageId: string,
    generationStatus: MessageStatus,
    latestEventSequence: number,
  ): SendMessageResultDto {
    return {
      conversationId,
      userMessageId,
      assistantMessageId,
      generationStatus,
      latestEventSequence,
    };
  }

  private async dispatchGeneration(assistantMessageId: string): Promise<void> {
    try {
      await this.jobs.dispatch(
        'conversation-generate-reply',
        { assistantMessageId },
        { lane: 'low' },
      );
    } catch (error) {
      // The queued assistant row is the durable dispatch record. The scheduler
      // retries it; returning 202 is correct even while SQS is unavailable.
      this.logger.warn(
        `Conversation generation dispatch deferred for ${assistantMessageId}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
    }
  }

  private async lockFirstMessage(
    tx: EntityManager,
    userId: string,
    clientMessageId: string,
  ): Promise<void> {
    const [lockA, lockB] = advisoryLockKeys(
      `conversation-create:${userId}:${clientMessageId}`,
    );
    await tx
      .getConnection()
      .execute(
        'select pg_advisory_xact_lock(?, ?)',
        [lockA, lockB],
        'all',
        tx.getTransactionContext(),
      );
  }

  private titleFor(message: string): string {
    const compact = message.trim().replace(/\s+/g, ' ');
    return compact.length <= CONVERSATION_TITLE_MAX
      ? compact
      : `${compact.slice(0, CONVERSATION_TITLE_MAX - 1)}…`;
  }

  private async latestMessages(
    conversationIds: string[],
  ): Promise<Map<string, LatestMessageRow>> {
    if (conversationIds.length === 0) return new Map();

    const placeholders = conversationIds.map(() => '?').join(', ');

    const rows = await this.em.getConnection().execute<
      (Omit<LatestMessageRow, 'assistantCompletedAt'> & {
        assistantCompletedAt: Date | string | null;
      })[]
    >(
      `
      select distinct on (u.conversation_id)
        u.conversation_id as "conversationId",
        u.content as "userContent",
        a.content as "assistantContent",
        a.status as "assistantStatus",
        a.completed_at as "assistantCompletedAt"
      from messages u
      left join messages a
        on a.reply_to_message_id = u.id
        and a.role = 'assistant'
      where u.conversation_id in (${placeholders})
        and u.role = 'user'
      order by
        u.conversation_id,
        u.ordinal desc
      `,
      conversationIds,
    );

    return new Map(
      rows.map((row) => [
        row.conversationId,
        {
          ...row,
          // Raw PostgreSQL timestamps are strings; compare Dates to lastReadAt.
          assistantCompletedAt:
            row.assistantCompletedAt == null
              ? null
              : new Date(row.assistantCompletedAt),
          userContent: this.decryptRawText(row.userContent),
          assistantContent:
            row.assistantContent == null
              ? null
              : this.decryptRawText(row.assistantContent),
        },
      ]),
    );
  }

  private decryptRawText(value: string): string {
    return this.encrypted.convertToJSValue(value) ?? '';
  }
}
