import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Logger,
  Param,
  Post,
  Query,
  Res,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiBody,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import type { Response } from 'express';

import { CurrentUserId, SkipApiEnvelope } from '@common/decorators';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';

import {
  ConversationDetailDto,
  ConversationUnreadStatusDto,
  AssistantMessageIdParamDto,
  ConversationDetailQueryDto,
  ConversationIdParamDto,
  ConversationMessageParamsDto,
  StreamEventsQueryDto,
  StreamEventDto,
  CreateConversationDto,
  CreateMessageDto,
  ListConversationsQueryDto,
  MarkConversationReadDto,
  ReportMessageDto,
  SendMessageResultDto,
} from '../dto';
import { ConversationService } from '../services/conversation.service';
import { ConversationStreamService } from '../services/conversation-stream.service';

const SSE_HEADERS = {
  'Content-Type': 'text/event-stream',
  'Cache-Control': 'no-cache, no-transform',
  Connection: 'keep-alive',
  'X-Accel-Buffering': 'no',
};
const HEARTBEAT_INTERVAL_MS = 15_000;

/**
 * Owner-scoped realtime conversations. JSON commands create durable work;
 * SSE only replays persisted worker events and never owns the generation.
 */
@ApiTags('Conversation')
@ApiBearerAuth()
@Controller()
@UseGuards(JwtAuthGuard)
export class ConversationController {
  private readonly logger = new Logger(ConversationController.name);

  constructor(
    private readonly conversation: ConversationService,
    private readonly stream: ConversationStreamService,
  ) {}

  @Get('conversations')
  @ApiOperation({ summary: 'List your recent conversations' })
  @ApiResponse({ status: 200, description: 'Cursor-paginated conversations' })
  listConversations(
    @CurrentUserId() userId: string,
    @Query() query: ListConversationsQueryDto,
  ) {
    return this.conversation.listConversations(userId, query);
  }

  @Get('conversations/unread-status')
  @ApiOperation({
    summary: 'Check for an unread completed reply in recent history',
  })
  @ApiResponse({
    status: 200,
    description: 'Unread reply status (wrapped in the standard API envelope)',
    schema: {
      type: 'object',
      required: ['hasUnreadReply'],
      properties: { hasUnreadReply: { type: 'boolean' } },
    },
  })
  @ApiResponse({ status: 401, description: 'Invalid or missing JWT' })
  getUnreadStatus(
    @CurrentUserId() userId: string,
  ): Promise<ConversationUnreadStatusDto> {
    return this.conversation.getUnreadStatus(userId);
  }

  @Get('conversations/:conversationId')
  @ApiOperation({ summary: 'Read a conversation and one message page' })
  @ApiResponse({ status: 200, type: ConversationDetailDto })
  @ApiResponse({
    status: 404,
    description: 'Conversation not found / not owned',
  })
  getConversation(
    @CurrentUserId() userId: string,
    @Param() { conversationId }: ConversationIdParamDto,
    @Query() query: ConversationDetailQueryDto,
  ) {
    return this.conversation.getConversation(userId, conversationId, query);
  }

  @Post('conversations')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiOperation({ summary: 'Create a conversation and queue its first reply' })
  @ApiResponse({ status: 202, type: SendMessageResultDto })
  @ApiResponse({
    status: 402,
    description: 'QUOTA-001 — Conversation quota exhausted',
  })
  createConversation(
    @CurrentUserId() userId: string,
    @Body() dto: CreateConversationDto,
  ): Promise<SendMessageResultDto> {
    return this.conversation.createConversation(userId, dto);
  }

  @Post('conversations/:conversationId/messages')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiOperation({ summary: 'Queue one follow-up Conversation message' })
  @ApiResponse({ status: 202, type: SendMessageResultDto })
  @ApiResponse({
    status: 409,
    description: 'RES-002 — generation already active',
  })
  sendMessage(
    @CurrentUserId() userId: string,
    @Param() { conversationId }: ConversationIdParamDto,
    @Body() dto: CreateMessageDto,
  ): Promise<SendMessageResultDto> {
    return this.conversation.sendMessage(userId, conversationId, dto);
  }

  @Post('conversations/:conversationId/messages/:userMessageId/retry')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiOperation({
    summary: 'Re-run the failed generation for one user message',
  })
  @ApiResponse({ status: 202, type: SendMessageResultDto })
  @ApiResponse({
    status: 409,
    description: 'RES-002 — generation is not in a failed state',
  })
  retryGeneration(
    @CurrentUserId() userId: string,
    @Param() { conversationId, userMessageId }: ConversationMessageParamsDto,
  ): Promise<SendMessageResultDto> {
    return this.conversation.retryGeneration(
      userId,
      conversationId,
      userMessageId,
    );
  }

  @Post('conversations/:conversationId/read')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: 'Mark a conversation as viewed' })
  @ApiBody({ type: MarkConversationReadDto, required: false })
  @ApiResponse({ status: 204, description: 'Conversation marked read' })
  @ApiResponse({
    status: 409,
    description: 'RES-002 — assistant message is not completed',
  })
  markRead(
    @CurrentUserId() userId: string,
    @Param() { conversationId }: ConversationIdParamDto,
    @Body() dto?: MarkConversationReadDto,
  ): Promise<void> {
    return this.conversation.markRead(
      userId,
      conversationId,
      dto?.assistantMessageId,
    );
  }

  @Post('messages/:assistantMessageId/report')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Report a conversation assistant response' })
  @ApiResponse({ status: 201, description: 'Report created' })
  report(
    @CurrentUserId() userId: string,
    @Param() { assistantMessageId }: AssistantMessageIdParamDto,
    @Body() dto: ReportMessageDto,
  ) {
    return this.conversation.report(userId, assistantMessageId, dto);
  }

  @Get('messages/:assistantMessageId/events')
  @SkipApiEnvelope()
  @ApiOperation({ summary: 'Replay/live-stream assistant events using SSE' })
  @ApiResponse({ status: 200, description: 'text/event-stream' })
  async streamEvents(
    @CurrentUserId() userId: string,
    @Param() { assistantMessageId }: AssistantMessageIdParamDto,
    @Query() query: StreamEventsQueryDto,
    @Headers('last-event-id') lastEventId: string | undefined,
    @Res() response: Response,
  ): Promise<void> {
    const after = query.after ?? this.parseLastEventId(lastEventId);
    // Validate ownership before committing the response to SSE. A 404 must
    // remain a normal API error rather than an opaque 200 stream frame.
    await this.stream.assertOwned(userId, assistantMessageId);
    response.writeHead(HttpStatus.OK, SSE_HEADERS);
    const abort = new AbortController();

    try {
      await this.streamWithHeartbeat(
        response,
        this.stream.events(userId, assistantMessageId, after, abort.signal),
        abort,
      );
    } catch (error) {
      this.logger.error(
        `Conversation SSE stream failed for ${assistantMessageId}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
    } finally {
      response.end();
    }
  }

  private parseLastEventId(lastEventId?: string): number {
    if (lastEventId === undefined || lastEventId === '') return 0;
    if (!/^\d+$/.test(lastEventId)) {
      throw new BadRequestException(
        'Last-Event-ID must be a non-negative integer',
      );
    }
    const sequence = Number(lastEventId);
    if (!Number.isSafeInteger(sequence)) {
      throw new BadRequestException('Last-Event-ID must be a safe integer');
    }
    return sequence;
  }

  private async streamWithHeartbeat(
    response: Response,
    events: AsyncIterable<StreamEventDto>,
    abort: AbortController,
  ): Promise<void> {
    let closed = false;
    const heartbeat = setInterval(() => {
      if (!closed && !response.writableEnded && !response.destroyed) {
        response.write(': heartbeat\n\n');
      }
    }, HEARTBEAT_INTERVAL_MS);
    const onClose = () => {
      closed = true;
      abort.abort();
      clearInterval(heartbeat);
    };
    response.on('close', onClose);

    try {
      for await (const event of events) {
        if (closed || response.destroyed) return;
        await this.writeEvent(response, event, abort.signal);
      }
    } finally {
      clearInterval(heartbeat);
      response.removeListener('close', onClose);
    }
  }

  private async writeEvent(
    response: Response,
    event: StreamEventDto,
    signal: AbortSignal,
  ): Promise<void> {
    const accepted = response.write(
      `id: ${event.sequence}\ndata: ${JSON.stringify(event)}\n\n`,
    );
    if (!accepted) {
      await new Promise<void>((resolve) => {
        const onDrain = () => done();
        const onAbort = () => done();
        const done = () => {
          response.removeListener('drain', onDrain);
          signal.removeEventListener('abort', onAbort);
          resolve();
        };
        response.once('drain', onDrain);
        signal.addEventListener('abort', onAbort, { once: true });
      });
    }
  }
}
