import {
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Logger,
  Param,
  Post,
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

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId, SkipApiEnvelope } from '@common/decorators';

import { RectificationService } from '../services/rectification.service';
import {
  SSE_HEADERS,
  HEARTBEAT_INTERVAL_MS,
  SYNTHETIC_INTERNAL_ERROR_EVENT,
} from '../constants';
import {
  ApplyRectificationDto,
  ApplyRectificationResponseDto,
  RecommendedRectificationDto,
  RectificationIdParamDto,
  RectificationSessionDto,
  RectifyTurnDto,
  SwapRectificationDto,
  SwapRectificationResponseDto,
} from '../dto';

/**
 * F03 rectification routes. `POST /rectification/sessions` is one
 * SSE-streamed endpoint reused for every Q&A turn (see the module's design
 * note) — session resolution (persistence + quota) runs first as a normal
 * throwable call so pre-stream failures become ordinary HTTP error responses
 * via the global filter; `response.writeHead` (with the extra
 * `X-Rectification-Session-Id` header) only happens after that succeeds.
 * Mirrors `tmp/backend_demo/src/chat/chat.controller.ts`'s `rectify()`
 * handler + `streamWithHeartbeat()`.
 */
@ApiTags('Rectification')
@ApiBearerAuth()
@Controller('rectification')
@UseGuards(JwtAuthGuard)
export class RectificationController {
  private readonly logger = new Logger(RectificationController.name);

  constructor(private readonly rectificationService: RectificationService) {}

  @Post('sessions')
  @SkipApiEnvelope()
  @ApiOperation({
    summary:
      'Start or continue a rectification Q&A turn (SSE stream, reused for every turn)',
  })
  @ApiResponse({
    status: 200,
    description: 'text/event-stream of RectificationEvent frames',
  })
  @ApiResponse({
    status: 400,
    description:
      'VAL-001 — invalid turn (missing window, question-count bound, wrong status)',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 402,
    description: 'QUOTA-001 — rectification-monthly quota exceeded',
  })
  async startOrContinueTurn(
    @CurrentUserId() userId: string,
    @Body() dto: RectifyTurnDto,
    @Res() response: Response,
    // The engine's reply language, not a catalog lookup — see
    // `resolveLanguage` in the service for why nestjs-i18n cannot supply it.
    @Headers('accept-language') acceptLanguage?: string,
  ): Promise<void> {
    const { session, stream } =
      await this.rectificationService.startOrContinueTurn(
        userId,
        dto,
        acceptLanguage,
      );

    response.setHeader('X-Rectification-Session-Id', session.id);
    response.writeHead(200, SSE_HEADERS);

    try {
      await this.streamWithHeartbeat(response, stream);
    } catch (err) {
      this.logger.error(
        `Unexpected error streaming rectification turn: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
      this.writeEvent(response, SYNTHETIC_INTERNAL_ERROR_EVENT);
    }
    response.end();
  }

  @Get('sessions')
  @ApiOperation({
    summary: "List the caller's rectification sessions (history, newest-first)",
  })
  @ApiResponse({
    status: 200,
    description:
      'array of RectificationSessionDto — each session with its Q&A events',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  listSessions(
    @CurrentUserId() userId: string,
  ): Promise<RectificationSessionDto[]> {
    return this.rectificationService.listSessions(userId);
  }

  @Get('recommended')
  @ApiOperation({
    summary:
      'Resolve where a rectification entry point should lead (entitlement, quota, free-swap window)',
  })
  @ApiResponse({
    status: 200,
    description:
      'RecommendedRectificationDto — reports entitlement/quota/free-swap facts; reserves nothing',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  getRecommended(
    @CurrentUserId() userId: string,
  ): Promise<RecommendedRectificationDto> {
    return this.rectificationService.getRecommended(userId);
  }

  @Post(':id/apply')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Apply a proposed rectification time, unlocking the life map',
  })
  @ApiResponse({
    status: 200,
    description: 'applied + access_mode=life_map + free_swap_until',
  })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — session is not Proposed',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 500,
    description: 'SRV-001 — core-vedic chart re-creation failed',
  })
  apply(
    @CurrentUserId() userId: string,
    @Param() { id }: RectificationIdParamDto,
    @Body() dto: ApplyRectificationDto,
  ): Promise<ApplyRectificationResponseDto> {
    return this.rectificationService.apply(userId, id, dto);
  }

  @Post(':id/swap')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Swap the applied time to another proposal within the free-swap window',
  })
  @ApiResponse({ status: 200, description: 'applied + free_swap_until' })
  @ApiResponse({ status: 400, description: 'VAL-001 — session is not Applied' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 402,
    description: 'QUOTA-001 — outside the free-swap window',
  })
  @ApiResponse({
    status: 500,
    description: 'SRV-001 — core-vedic chart re-creation failed',
  })
  swap(
    @CurrentUserId() userId: string,
    @Param() { id }: RectificationIdParamDto,
    @Body() dto: SwapRectificationDto,
  ): Promise<SwapRectificationResponseDto> {
    return this.rectificationService.swap(userId, id, dto);
  }

  private writeEvent(response: Response, event: unknown): void {
    response.write(`data: ${JSON.stringify(event)}\n\n`);
  }

  /**
   * Wraps a streaming handler's for-await loop with a periodic SSE comment
   * heartbeat so a long silent gap between upstream events never looks like a
   * dead connection to a proxy/browser. Mirrors
   * `tmp/backend_demo/src/chat/chat.controller.ts`'s `streamWithHeartbeat`.
   */
  private async streamWithHeartbeat<T>(
    response: Response,
    source: AsyncIterable<T>,
  ): Promise<void> {
    let isClosed = false;

    const heartbeat = setInterval(() => {
      if (!response.writableEnded && !response.destroyed && !isClosed) {
        response.write(': heartbeat\n\n');
      }
    }, HEARTBEAT_INTERVAL_MS);

    const onClose = () => {
      isClosed = true;
      clearInterval(heartbeat);
    };
    response.on('close', onClose);

    try {
      for await (const event of source) {
        if (isClosed || response.destroyed) break;
        this.writeEvent(response, event);
      }
    } finally {
      clearInterval(heartbeat);
      response.removeListener('close', onClose);
    }
  }
}
