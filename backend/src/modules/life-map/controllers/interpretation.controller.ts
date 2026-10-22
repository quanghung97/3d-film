import {
  Controller,
  Get,
  HttpStatus,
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

import { AppException } from '@common/exceptions';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { SkipApiEnvelope } from '@common/decorators';
import { CurrentUserId } from '@common/decorators';
import { PaginatedResponseDto } from '@common/dto';

import { LifeMapService } from '../services/life-map.service';
import { InterpretationQueryDto } from '../dto/interpretation-query.dto';
import { InterpretationDto } from '../dto/interpretation.dto';
import { InterpretationSummaryDto } from '../dto/interpretation-summary.dto';
import { ListInterpretationsQueryDto } from '../dto/list-interpretations-query.dto';
import { InterpretationDomain, LifeMapMode } from '../enums';
import type { InterpretationStreamEventDto } from '../dto';

const SSE_HEADERS = {
  'Content-Type': 'text/event-stream',
  'Cache-Control': 'no-cache, no-transform',
  Connection: 'keep-alive',
  'X-Accel-Buffering': 'no',
};
const HEARTBEAT_INTERVAL_MS = 15_000;

/**
 * F05 life-map interpretations routes (owner-only, JWT-protected).
 *
 *   GET /interpretations/stream?domain&scope&date&personaId → replay/generate via SSE
 *   GET /interpretations?domain&scope&date&personaId → cached-or-generated interpretation
 */
@ApiTags('Life Map')
@ApiBearerAuth()
@Controller('interpretations')
@UseGuards(JwtAuthGuard)
export class InterpretationController {
  constructor(private readonly lifeMapService: LifeMapService) {}

  @Get('stream')
  @SkipApiEnvelope()
  @ApiOperation({
    summary:
      'Stream a cached-or-generated interpretation; omit scope/date to reuse the original all-time topic reading until birth-chart invalidation',
  })
  @ApiResponse({ status: 200, description: 'text/event-stream' })
  async streamInterpretation(
    @CurrentUserId() userId: string,
    @Query() query: InterpretationQueryDto,
    @Res() response: Response,
  ): Promise<void> {
    response.writeHead(HttpStatus.OK, SSE_HEADERS);
    let closed = false;
    let sequence = 0;
    const heartbeat = setInterval(() => {
      if (!closed && !response.writableEnded && !response.destroyed) {
        response.write(': heartbeat\n\n');
      }
    }, HEARTBEAT_INTERVAL_MS);
    const onClose = () => {
      closed = true;
      clearInterval(heartbeat);
    };
    response.on('close', onClose);

    const writeEvent = async (event: InterpretationStreamEventDto) => {
      if (closed || response.writableEnded || response.destroyed) return;
      const accepted = response.write(
        `id: ${event.sequence}\ndata: ${JSON.stringify(event)}\n\n`,
      );
      if (!accepted) {
        await new Promise<void>((resolve) => {
          const done = () => {
            response.removeListener('drain', onDrain);
            response.removeListener('close', done);
            resolve();
          };
          const onDrain = () => done();
          response.once('drain', onDrain);
          response.once('close', done);
        });
      }
    };

    // Flush headers immediately so the mobile receive timeout measures idle
    // time between SSE frames, not the full LLM generation duration.
    response.write(': connected\n\n');
    try {
      const interpretation = await this.lifeMapService.getOrGenerate(
        userId,
        {
          domain: query.domain ?? InterpretationDomain.SUMMARY,
          scope: query.scope,
          date: query.date ? new Date(query.date) : undefined,
          mode: query.mode ?? LifeMapMode.VEDIC,
          personaId: query.personaId,
          language: query.language,
        },
        (content) =>
          writeEvent({
            sequence: ++sequence,
            kind: 'text_delta',
            content,
          }),
      );
      await writeEvent({
        sequence: ++sequence,
        kind: 'done',
        interpretation: InterpretationDto.fromEntity(interpretation),
      });
    } catch (error) {
      if (!closed) {
        await writeEvent({
          sequence: ++sequence,
          kind: 'error',
          code: error instanceof AppException ? error.code : 'AI-001',
        });
      }
    } finally {
      clearInterval(heartbeat);
      response.removeListener('close', onClose);
      if (!response.writableEnded) response.end();
    }
  }

  @Get()
  @ApiOperation({
    summary:
      'Get a cached-or-generated life-map interpretation; omit scope/date to reuse the original all-time topic reading until birth-chart invalidation',
  })
  @ApiResponse({
    status: 200,
    description: 'interpretation (cached or generated)',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 / AUTH-003' })
  @ApiResponse({ status: 503, description: 'AI-001 — engine unavailable' })
  async getInterpretation(
    @CurrentUserId() userId: string,
    @Query() query: InterpretationQueryDto,
  ): Promise<InterpretationDto> {
    const interpretation = await this.lifeMapService.getOrGenerate(userId, {
      domain: query.domain ?? InterpretationDomain.SUMMARY,
      scope: query.scope,
      date: query.date ? new Date(query.date) : undefined,
      mode: query.mode ?? LifeMapMode.VEDIC,
      personaId: query.personaId,
      language: query.language,
    });
    return InterpretationDto.fromEntity(interpretation);
  }

  @Get('history')
  @ApiOperation({
    summary:
      'List your cached interpretations (history, paginated, optionally filtered by domain) — `content` omitted',
  })
  @ApiResponse({
    status: 200,
    description: 'paginated list of interpretation summaries (no `content`)',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001' })
  async listInterpretations(
    @CurrentUserId() userId: string,
    @Query() query: ListInterpretationsQueryDto,
  ): Promise<PaginatedResponseDto<InterpretationSummaryDto>> {
    return this.lifeMapService.listInterpretations(userId, query);
  }
}
