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
import type { Response } from 'express';
import { I18nLang } from 'nestjs-i18n';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { Language } from '@common/enums';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import {
  CurrentUser,
  CurrentUserId,
  SkipApiEnvelope,
} from '@common/decorators';
import { PaginationQueryDto, PaginatedResponseDto } from '@common/dto';

import { SynastryService } from '../services/synastry.service';
import {
  CreateProfileDto,
  CreateTurnDto,
  SynastryProfileDto,
  SynastryTurnDto,
  SynastryStreamEventDto,
  SynastryStreamQueryDto,
  SynastryTurnIdParamDto,
  SynastryWalletDto,
} from '../dto';
import { SynastryWalletService } from '../services/synastry-wallet.service';
import { SynastryStreamService } from '../services/synastry-stream.service';

const SSE_HEADERS = {
  'Content-Type': 'text/event-stream',
  'Cache-Control': 'no-cache, no-transform',
  Connection: 'keep-alive',
  'X-Accel-Buffering': 'no',
};
const HEARTBEAT_INTERVAL_MS = 15_000;

/**
 * F11 "Vedic Partner" routes (owner-only, JWT-protected).
 *
 *   POST   /synastry                → 202, spend a pooled turn + queue reply
 *   POST   /synastry/profiles      → 201, save a partner profile (no edit/delete)
 *   GET    /synastry/profiles      → list saved partner profiles
 *   GET    /synastry               → list your turns (answer hidden until opened)
 *   GET    /synastry/:id           → read one turn (answer stays hidden)
 *   GET    /synastry/:id/events    → SSE replay of an opened narrative
 *   POST   /synastry/:id/open      → reveal a sealed answer in full
 */
@ApiTags('Synastry')
@ApiBearerAuth()
@Controller('synastry')
@UseGuards(JwtAuthGuard)
export class SynastryController {
  constructor(
    private readonly synastry: SynastryService,
    private readonly wallet: SynastryWalletService,
    private readonly stream: SynastryStreamService,
  ) {}

  private readonly logger = new Logger(SynastryController.name);

  @Post()
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiOperation({
    summary: 'Spend a pooled turn and queue a compatibility reply',
  })
  @ApiResponse({ status: 202, description: 'accepted — turn queued for reply' })
  @ApiResponse({
    status: 401,
    description: 'AUTH-001 / AUTH-003 — invalid JWT / content locked',
  })
  @ApiResponse({ status: 402, description: 'QUOTA-001 — turn pool exhausted' })
  @ApiResponse({ status: 404, description: 'profile not found / not owned' })
  async sendTurn(
    @CurrentUserId() userId: string,
    @Body() dto: CreateTurnDto,
    @I18nLang() language: string = 'en',
    @CurrentUser() user?: { language?: unknown },
  ): Promise<SynastryTurnDto> {
    const languageValues = Object.values(Language) as string[];
    const requestLanguage = language.toLowerCase().split('-')[0];
    const resolvedLanguage =
      dto.language ??
      (typeof user?.language === 'string' &&
      languageValues.includes(user.language)
        ? (user.language as Language)
        : languageValues.includes(requestLanguage)
          ? (requestLanguage as Language)
          : Language.EN);
    return this.synastry.sendTurn(userId, dto, resolvedLanguage);
  }

  @Post('profiles')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Save a partner profile (no edit/delete)' })
  @ApiResponse({ status: 201, description: 'partner profile created' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 402,
    description: 'QUOTA-001 — saved-profile cap reached',
  })
  async createProfile(
    @CurrentUserId() userId: string,
    @Body() dto: CreateProfileDto,
  ): Promise<SynastryProfileDto> {
    return this.synastry.createProfile(userId, dto);
  }

  @Get('profiles')
  @ApiOperation({ summary: 'List your saved partner profiles' })
  @ApiResponse({ status: 200, description: 'list of partner profiles' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async getProfiles(
    @CurrentUserId() userId: string,
  ): Promise<SynastryProfileDto[]> {
    return this.synastry.getProfiles(userId);
  }

  @Get()
  @ApiOperation({
    summary: 'List your synastry turns (answer hidden until opened)',
  })
  @ApiResponse({ status: 200, description: 'paginated list of synastry turns' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async getTurns(
    @CurrentUserId() userId: string,
    @Query() query: PaginationQueryDto,
  ): Promise<PaginatedResponseDto<SynastryTurnDto>> {
    return this.synastry.getTurns(userId, query);
  }

  @Get('wallet')
  @ApiOperation({ summary: 'Current synastry wallet pool state' })
  @ApiResponse({ status: 200, description: 'wallet pool state' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async getWallet(@CurrentUserId() userId: string): Promise<SynastryWalletDto> {
    return this.wallet.getSnapshot(userId);
  }

  @Get(':id')
  @ApiOperation({
    summary: 'Read one turn (answer stays hidden until opened)',
  })
  @ApiResponse({
    status: 200,
    description: 'the turn, without reading content',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 404, description: 'turn not found / not owned' })
  async getTurn(
    @CurrentUserId() userId: string,
    @Param() { id }: SynastryTurnIdParamDto,
  ): Promise<SynastryTurnDto> {
    return this.synastry.getTurn(userId, id);
  }

  @Get(':id/events')
  @SkipApiEnvelope()
  @ApiOperation({
    summary: 'Replay/live-stream an opened reading narrative using SSE',
  })
  @ApiResponse({
    status: 200,
    description: 'text/event-stream of SynastryStreamEvent frames',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 403,
    description: 'turn not opened / locked',
  })
  @ApiResponse({ status: 404, description: 'turn not found / not owned' })
  async streamTurnEvents(
    @CurrentUserId() userId: string,
    @Param() { id }: SynastryTurnIdParamDto,
    @Query() query: SynastryStreamQueryDto,
    @Headers('last-event-id') lastEventId: string | undefined,
    @Res() response: Response,
  ): Promise<void> {
    const after = query.after || this.parseLastEventId(lastEventId);
    // Authorize before committing the response to SSE, so a sealed/locked
    // refusal stays an ordinary HTTP error instead of an opaque 200 frame.
    await this.stream.assertStreamable(userId, id);
    response.writeHead(HttpStatus.OK, SSE_HEADERS);
    const abort = new AbortController();

    try {
      await this.streamWithHeartbeat(
        response,
        this.stream.events(userId, id, after, abort.signal),
        abort,
      );
    } catch (error) {
      this.logger.error(
        `Synastry SSE stream failed for ${id}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
    } finally {
      response.end();
    }
  }

  @Post(':id/open')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Reveal a sealed answer in full',
  })
  @ApiResponse({ status: 200, description: 'answer revealed' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 404, description: 'turn not found / not owned' })
  async openTurn(
    @CurrentUserId() userId: string,
    @Param() { id }: SynastryTurnIdParamDto,
  ): Promise<SynastryTurnDto> {
    return this.synastry.openTurn(userId, id);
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

  /**
   * Wraps the reader with a periodic SSE comment heartbeat so a long silent
   * gap never looks like a dead connection to a proxy, and aborts the reader
   * as soon as the client disconnects.
   */
  private async streamWithHeartbeat(
    response: Response,
    events: AsyncIterable<SynastryStreamEventDto>,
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
    event: SynastryStreamEventDto,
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
