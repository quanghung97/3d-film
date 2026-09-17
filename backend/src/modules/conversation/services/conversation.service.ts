import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { randomUUID } from 'node:crypto';

import { CursorMeta, PaginatedResponseDto } from '@common/dto';
import { AppException } from '@common/exceptions';
import { paginateByCursor } from '@common/helpers';
import { QuotaService } from '@common/quota';
import { JobDispatcher } from '@common/sqs/services';
import { advisoryLockKeys } from '@common/sqs/helpers';

import { User } from '@/modules/users/entities/user.entity';

import {
  CONVERSATIONS_LIST_WINDOW_MS,
  CONVERSATION_TITLE_MAX,
} from '../constants';
import { Conversation, Message, MessageReport, StreamEvent } from '../entities';
import {
  MessageRole,
  MessageStatus,
  MessageQuotaState,
  StreamEventKind,
} from '../enums';
import {
  ConversationDetailDto,
  ConversationSummaryDto,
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
  content: string;
  role: MessageRole;
  status: MessageStatus;
  completedAt: Date | null;
};

/**
 * API-facing conversation facade. It owns durable command/read state and
 * hands model execution to the SQS worker. The worker is intentionally not
 * awaited here: an accepted message must remain valid without an SSE client.
 */
@Injectable()
export class ConversationService {
  private readonly logger = new Logger(ConversationService.name);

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
          mode: user.conversationMode,
          personaId: user.conversationPersonaId,
          language: dto.language,
          currentLatitude: dto.currentLatitude ?? null,
          currentLongitude: dto.currentLongitude ?? null,
          title: this.titleFor(dto.message),
          lastMessageAt: now,
          nextOrdinal: 3,
          initialClientMessageId: dto.clientMessageId,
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
      { userId, lastMessageAt: { $gte: since } },
      query,
      { orderBy: { lastMessageAt: 'DESC', id: 'DESC' } },
    );
    const latest = await this.latestMessages(page.data.map((row) => row.id));
    return new PaginatedResponseDto(
      page.data.map((conversation) => {
        const message = latest.get(conversation.id);
        const status = message?.status ?? MessageStatus.QUEUED;
        const hasUnreadReply =
          message?.role === MessageRole.ASSISTANT &&
          status === MessageStatus.COMPLETED &&
          (!conversation.lastReadAt ||
            (!!message.completedAt &&
              message.completedAt > conversation.lastReadAt));
        return ConversationSummaryDto.fromEntity(conversation, {
          latestMessagePreview: message?.content || conversation.title,
          latestGenerationStatus: status,
          hasUnreadReply,
        });
      }),
      page.meta,
    );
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

  async markRead(userId: string, conversationId: string): Promise<void> {
    const conversation = await this.em.findOne(Conversation, {
      id: conversationId,
      userId,
    });
    if (!conversation) {
      throw new NotFoundException(`Conversation ${conversationId} not found`);
    }
    conversation.lastReadAt = new Date();
    await this.em.flush();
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
      if (
        assistant.status !== MessageStatus.COMPLETED &&
        assistant.status !== MessageStatus.FAILED
      ) {
        throw new AppException('RES-002', 409);
      }
      const conversation = await tx.findOne(Conversation, {
        id: assistant.conversationId,
        userId,
      });
      if (!conversation)
        throw new NotFoundException(`Conversation message not found`);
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
    // REASON: PostgreSQL DISTINCT ON returns one latest message per arbitrary
    // conversation set in one bounded query; UUID-only entities have no ORM
    // relation to populate, and one query per summary would be N+1.
    const placeholders = conversationIds.map(() => '?').join(', ');
    const rows = await this.em.getConnection().execute<LatestMessageRow[]>(
      `select distinct on (conversation_id)
          conversation_id as "conversationId",
          content,
          role,
          status,
          completed_at as "completedAt"
        from messages
        where conversation_id in (${placeholders})
          -- A failed generation is withheld from the detail transcript, so it
          -- must not become the list preview either: its content is empty and
          -- the two surfaces would tell contradictory stories.
          and not (role = 'assistant' and status = 'failed')
        order by conversation_id, ordinal desc`,
      conversationIds,
    );
    return new Map(rows.map((row) => [row.conversationId, row]));
  }
}
