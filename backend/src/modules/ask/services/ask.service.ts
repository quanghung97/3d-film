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
  ASK_CONVERSATION_TITLE_MAX,
  ASK_CONVERSATIONS_LIST_WINDOW_MS,
} from '../constants';
import {
  AskConversation,
  AskMessage,
  AskReport,
  AskStreamEvent,
} from '../entities';
import {
  AskMessageRole,
  AskMessageStatus,
  AskQuotaState,
  AskStreamEventKind,
} from '../enums';
import {
  AskConversationDetailDto,
  AskConversationSummaryDto,
  AskMessageDto,
  AskReportDto,
  ConversationDetailQueryDto,
  CreateConversationDto,
  CreateMessageDto,
  ListConversationsQueryDto,
  ReportAskMessageDto,
  SendAskMessageResultDto,
} from '../dto';

type LatestMessageRow = {
  conversationId: string;
  content: string;
  role: AskMessageRole;
  status: AskMessageStatus;
  completedAt: Date | null;
};

/**
 * API-facing Ask conversation facade. It owns durable command/read state and
 * hands model execution to the SQS worker. The worker is intentionally not
 * awaited here: an accepted message must remain valid without an SSE client.
 */
@Injectable()
export class AskService {
  private readonly logger = new Logger(AskService.name);

  constructor(
    private readonly em: EntityManager,
    private readonly quota: QuotaService,
    private readonly jobs: JobDispatcher,
  ) {}

  async createConversation(
    userId: string,
    dto: CreateConversationDto,
  ): Promise<SendAskMessageResultDto> {
    const outcome = await this.em.transactional(async (tx) => {
      await this.lockFirstMessage(tx, userId, dto.clientMessageId);
      const existing = await tx.findOne(AskConversation, {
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
        'ask-daily',
        tx,
        now,
        user.timezone,
      );

      const conversationId = randomUUID();
      const userMessageId = randomUUID();
      const assistantMessageId = randomUUID();
      const conversation = tx.create(
        AskConversation,
        {
          id: conversationId,
          userId,
          mode: user.askMode,
          personaId: user.askPersonaId,
          language: dto.language,
          currentLatitude: dto.currentLatitude,
          currentLongitude: dto.currentLongitude,
          title: this.titleFor(dto.message),
          lastMessageAt: now,
          nextOrdinal: 3,
          initialClientMessageId: dto.clientMessageId,
        },
        { partial: true },
      );
      const userMessage = tx.create(
        AskMessage,
        {
          id: userMessageId,
          conversationId,
          role: AskMessageRole.USER,
          ordinal: 1,
          content: dto.message,
          status: AskMessageStatus.COMPLETED,
          clientMessageId: dto.clientMessageId,
          quotaState: AskQuotaState.RESERVED,
          quotaKey,
          latestEventSequence: 0,
          completedAt: now,
        },
        { partial: true },
      );
      const assistantMessage = tx.create(
        AskMessage,
        {
          id: assistantMessageId,
          conversationId,
          role: AskMessageRole.ASSISTANT,
          ordinal: 2,
          content: '',
          status: AskMessageStatus.QUEUED,
          replyToMessageId: userMessageId,
          latestEventSequence: 1,
          nextDispatchAt: now,
        },
        { partial: true },
      );
      const queued = tx.create(
        AskStreamEvent,
        {
          id: randomUUID(),
          assistantMessageId,
          sequence: 1,
          kind: AskStreamEventKind.STATUS,
          payload: { status: AskMessageStatus.QUEUED },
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
  ): Promise<SendAskMessageResultDto> {
    const outcome = await this.em.transactional(async (tx) => {
      const conversation = await tx.findOne(
        AskConversation,
        { id: conversationId, userId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );
      if (!conversation) {
        throw new NotFoundException(
          `Ask conversation ${conversationId} not found`,
        );
      }

      const duplicate = await tx.findOne(AskMessage, {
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

      const active = await tx.findOne(AskMessage, {
        conversationId,
        role: AskMessageRole.ASSISTANT,
        status: { $in: [AskMessageStatus.QUEUED, AskMessageStatus.GENERATING] },
      });
      if (active) throw new AppException('RES-002', 409);

      const user = await tx.findOne(User, { id: userId });
      if (!user) throw new NotFoundException(`User ${userId} not found`);

      const now = new Date();
      const quotaKey = await this.quota.reserve(
        { userId },
        'ask-daily',
        tx,
        now,
        user.timezone,
      );
      const userMessageId = randomUUID();
      const assistantMessageId = randomUUID();
      const userMessage = tx.create(
        AskMessage,
        {
          id: userMessageId,
          conversationId,
          role: AskMessageRole.USER,
          ordinal: conversation.nextOrdinal,
          content: dto.message,
          status: AskMessageStatus.COMPLETED,
          clientMessageId: dto.clientMessageId,
          quotaState: AskQuotaState.RESERVED,
          quotaKey,
          latestEventSequence: 0,
          completedAt: now,
        },
        { partial: true },
      );
      const assistantMessage = tx.create(
        AskMessage,
        {
          id: assistantMessageId,
          conversationId,
          role: AskMessageRole.ASSISTANT,
          ordinal: conversation.nextOrdinal + 1,
          content: '',
          status: AskMessageStatus.QUEUED,
          replyToMessageId: userMessageId,
          latestEventSequence: 1,
          nextDispatchAt: now,
        },
        { partial: true },
      );
      const queued = tx.create(
        AskStreamEvent,
        {
          id: randomUUID(),
          assistantMessageId,
          sequence: 1,
          kind: AskStreamEventKind.STATUS,
          payload: { status: AskMessageStatus.QUEUED },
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
  ): Promise<PaginatedResponseDto<AskConversationSummaryDto>> {
    const since = new Date(Date.now() - ASK_CONVERSATIONS_LIST_WINDOW_MS);
    const page = await paginateByCursor(
      this.em,
      AskConversation,
      { userId, lastMessageAt: { $gte: since } },
      query,
      { orderBy: { lastMessageAt: 'DESC', id: 'DESC' } },
    );
    const latest = await this.latestMessages(page.data.map((row) => row.id));
    return new PaginatedResponseDto(
      page.data.map((conversation) => {
        const message = latest.get(conversation.id);
        const status = message?.status ?? AskMessageStatus.QUEUED;
        const hasUnreadReply =
          message?.role === AskMessageRole.ASSISTANT &&
          status === AskMessageStatus.COMPLETED &&
          (!conversation.lastReadAt ||
            (!!message.completedAt &&
              message.completedAt > conversation.lastReadAt));
        return AskConversationSummaryDto.fromEntity(conversation, {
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
  ): Promise<AskConversationDetailDto> {
    const conversation = await this.em.findOne(AskConversation, {
      id: conversationId,
      userId,
    });
    if (!conversation) {
      throw new NotFoundException(
        `Ask conversation ${conversationId} not found`,
      );
    }
    const page = await paginateByCursor(
      this.em,
      AskMessage,
      { conversationId },
      query,
      { orderBy: { ordinal: 'DESC', id: 'DESC' } },
    );
    return AskConversationDetailDto.fromEntity(
      conversation,
      page.data.reverse().map((message) => AskMessageDto.fromEntity(message)),
      page.meta as CursorMeta,
    );
  }

  async markRead(userId: string, conversationId: string): Promise<void> {
    const conversation = await this.em.findOne(AskConversation, {
      id: conversationId,
      userId,
    });
    if (!conversation) {
      throw new NotFoundException(
        `Ask conversation ${conversationId} not found`,
      );
    }
    conversation.lastReadAt = new Date();
    await this.em.flush();
  }

  async report(
    userId: string,
    assistantMessageId: string,
    dto: ReportAskMessageDto,
  ): Promise<AskReportDto> {
    return this.em.transactional(async (tx) => {
      const assistant = await tx.findOne(AskMessage, {
        id: assistantMessageId,
        role: AskMessageRole.ASSISTANT,
      });
      if (!assistant) throw new NotFoundException(`Ask message not found`);
      if (
        assistant.status !== AskMessageStatus.COMPLETED &&
        assistant.status !== AskMessageStatus.FAILED
      ) {
        throw new AppException('RES-002', 409);
      }
      const conversation = await tx.findOne(AskConversation, {
        id: assistant.conversationId,
        userId,
      });
      if (!conversation) throw new NotFoundException(`Ask message not found`);
      const report = tx.create(
        AskReport,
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
    conversation: AskConversation,
    clientMessageId: string,
  ): Promise<SendAskMessageResultDto> {
    const userMessage = await tx.findOne(AskMessage, {
      conversationId: conversation.id,
      clientMessageId,
    });
    if (!userMessage) {
      throw new NotFoundException(`Ask message not found`);
    }
    return this.acceptedForUserMessage(tx, conversation.id, userMessage);
  }

  private async acceptedForUserMessage(
    tx: EntityManager,
    conversationId: string,
    userMessage: AskMessage,
  ): Promise<SendAskMessageResultDto> {
    const assistant = await tx.findOne(AskMessage, {
      conversationId,
      replyToMessageId: userMessage.id,
      role: AskMessageRole.ASSISTANT,
    });
    if (!assistant)
      throw new NotFoundException(`Ask assistant message not found`);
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
    generationStatus: AskMessageStatus,
    latestEventSequence: number,
  ): SendAskMessageResultDto {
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
        'ask-generate-reply',
        { assistantMessageId },
        { lane: 'low' },
      );
    } catch (error) {
      // The queued assistant row is the durable dispatch record. The scheduler
      // retries it; returning 202 is correct even while SQS is unavailable.
      this.logger.warn(
        `Ask generation dispatch deferred for ${assistantMessageId}: ${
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
      `ask-conversation-create:${userId}:${clientMessageId}`,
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
    return compact.length <= ASK_CONVERSATION_TITLE_MAX
      ? compact
      : `${compact.slice(0, ASK_CONVERSATION_TITLE_MAX - 1)}…`;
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
        from ask_messages
        where conversation_id in (${placeholders})
        order by conversation_id, ordinal desc`,
      conversationIds,
    );
    return new Map(rows.map((row) => [row.conversationId, row]));
  }
}
