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
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import type { Response } from 'express';

import { CurrentUserId, SkipApiEnvelope } from '@common/decorators';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';

import {
  AskConversationDetailDto,
  AskAssistantMessageIdParamDto,
  AskConversationDetailQueryDto,
  AskConversationIdParamDto,
  AskStreamEventsQueryDto,
  AskStreamEventDto,
  CreateConversationDto,
  CreateMessageDto,
  ListConversationsQueryDto,
  ReportAskMessageDto,
  SendAskMessageResultDto,
} from '../dto';
import { AskService } from '../services/ask.service';
import { AskStreamService } from '../services/ask-stream.service';

const SSE_HEADERS = {
  'Content-Type': 'text/event-stream',
  'Cache-Control': 'no-cache, no-transform',
  Connection: 'keep-alive',
  'X-Accel-Buffering': 'no',
};
const HEARTBEAT_INTERVAL_MS = 15_000;

/**
 * Owner-scoped realtime Ask conversations. JSON commands create durable work;
 * SSE only replays persisted worker events and never owns the generation.
 */
@ApiTags('Ask')
@ApiBearerAuth()
@Controller('ask')
@UseGuards(JwtAuthGuard)
export class AskController {
  private readonly logger = new Logger(AskController.name);

  constructor(
    private readonly ask: AskService,
    private readonly stream: AskStreamService,
  ) {}

  @Get('conversations')
  @ApiOperation({ summary: 'List your recent Ask conversations' })
  @ApiResponse({ status: 200, description: 'Cursor-paginated conversations' })
  listConversations(
    @CurrentUserId() userId: string,
    @Query() query: ListConversationsQueryDto,
  ) {
    return this.ask.listConversations(userId, query);
  }

  @Get('conversations/:id')
  @ApiOperation({ summary: 'Read a conversation and one message page' })
  @ApiResponse({ status: 200, type: AskConversationDetailDto })
  @ApiResponse({
    status: 404,
    description: 'Conversation not found / not owned',
  })
  getConversation(
    @CurrentUserId() userId: string,
    @Param() { id }: AskConversationIdParamDto,
    @Query() query: AskConversationDetailQueryDto,
  ) {
    return this.ask.getConversation(userId, id, query);
  }

  @Post('conversations')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiOperation({ summary: 'Create a conversation and queue its first reply' })
  @ApiResponse({ status: 202, type: SendAskMessageResultDto })
  @ApiResponse({ status: 402, description: 'QUOTA-001 — Ask quota exhausted' })
  createConversation(
    @CurrentUserId() userId: string,
    @Body() dto: CreateConversationDto,
  ): Promise<SendAskMessageResultDto> {
    return this.ask.createConversation(userId, dto);
  }

  @Post('conversations/:id/messages')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiOperation({ summary: 'Queue one follow-up Ask message' })
  @ApiResponse({ status: 202, type: SendAskMessageResultDto })
  @ApiResponse({
    status: 409,
    description: 'RES-002 — generation already active',
  })
  sendMessage(
    @CurrentUserId() userId: string,
    @Param() { id }: AskConversationIdParamDto,
    @Body() dto: CreateMessageDto,
  ): Promise<SendAskMessageResultDto> {
    return this.ask.sendMessage(userId, id, dto);
  }

  @Post('conversations/:id/read')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: 'Mark an Ask conversation as viewed' })
  @ApiResponse({ status: 204, description: 'Conversation marked read' })
  markRead(
    @CurrentUserId() userId: string,
    @Param() { id }: AskConversationIdParamDto,
  ): Promise<void> {
    return this.ask.markRead(userId, id);
  }

  @Post('messages/:assistantMessageId/report')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Report an Ask assistant response' })
  @ApiResponse({ status: 201, description: 'Report created' })
  report(
    @CurrentUserId() userId: string,
    @Param() { assistantMessageId }: AskAssistantMessageIdParamDto,
    @Body() dto: ReportAskMessageDto,
  ) {
    return this.ask.report(userId, assistantMessageId, dto);
  }

  @Get('messages/:assistantMessageId/events')
  @SkipApiEnvelope()
  @ApiOperation({ summary: 'Replay/live-stream assistant events using SSE' })
  @ApiResponse({ status: 200, description: 'text/event-stream' })
  async streamEvents(
    @CurrentUserId() userId: string,
    @Param() { assistantMessageId }: AskAssistantMessageIdParamDto,
    @Query() query: AskStreamEventsQueryDto,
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
        `Ask SSE stream failed for ${assistantMessageId}: ${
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
    events: AsyncIterable<AskStreamEventDto>,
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
    event: AskStreamEventDto,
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
