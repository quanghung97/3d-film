import {
  Body,
  Controller,
  Header,
  HttpCode,
  HttpStatus,
  Post,
  UseGuards,
  HttpException,
  Logger,
  NotFoundException,
  PreconditionFailedException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { status } from '@grpc/grpc-js';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUserId } from '@common/decorators';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { JobDispatcher } from '@common/sqs/services';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { ChartFilmDto } from '../dto/chart-film.dto';
import { VedicChartFilmClient } from '../services/vedic-chart-film-client.service';
import {
  FILM_PREPARATION_WINDOW_MS,
  PREPARE_CHART_FILM,
  filmPollDelay,
  filmRequestLocale,
  type ChartFilmPreparationCommand,
} from '../interfaces/chart-film-preparation.interface';

@ApiTags('Vedic')
@ApiBearerAuth()
@Controller('vedic/chart-film')
@UseGuards(JwtAuthGuard)
export class VedicChartFilmController {
  private readonly logger = new Logger(VedicChartFilmController.name);

  constructor(
    private readonly film: VedicChartFilmClient,
    private readonly identity: CustomerChartResolverService,
    private readonly jobs: JobDispatcher,
  ) {}

  @Post()
  @HttpCode(HttpStatus.OK)
  @Header('Cache-Control', 'private, no-store')
  @ApiOperation({
    summary: 'Start or read a personalized chart film',
  })
  async requestFilm(
    @CurrentUserId() userId: string,
    @Body() dto: ChartFilmDto,
  ) {
    const chart = await this.identity.getVerifiedChartRef(userId);
    const { notifyWhenReady, ...request } = dto;
    const locale = filmRequestLocale(request.locale);
    let response: Awaited<ReturnType<VedicChartFilmClient['requestFilm']>>;
    try {
      response = await this.film.requestFilm({ ...request, locale, ...chart });
    } catch (error) {
      const code = (error as { code?: number })?.code;
      if (code === status.NOT_FOUND)
        throw new NotFoundException('Chart unavailable');
      if (code === status.FAILED_PRECONDITION)
        throw new PreconditionFailedException('Chart film unavailable');
      if (code === status.RESOURCE_EXHAUSTED)
        throw new HttpException('Chart film request limit reached', 429);
      this.logger.error(
        `Chart film request failed (gRPC code ${code ?? 'none'}): ${
          (error as Error)?.message ?? String(error)
        }`,
      );
      throw new ServiceUnavailableException('Chart film service unavailable');
    }
    if (
      response.status === 'ready' &&
      locale &&
      response.manifest?.locale !== locale
    ) {
      this.logger.warn(
        `Chart film response did not match requested locale ${locale}`,
      );
      throw new ServiceUnavailableException('Chart film language unavailable');
    }
    if (notifyWhenReady && response.status === 'pending') {
      const command: ChartFilmPreparationCommand = {
        userId,
        chartId: chart.chartId,
        locale,
        mode: dto.mode,
        expiresAt: Date.now() + FILM_PREPARATION_WINDOW_MS,
      };
      // The ready push is best-effort: a queue failure must not hide a Film
      // that Core is already preparing for the client polling this endpoint.
      await this.jobs
        .dispatch(PREPARE_CHART_FILM, command, {
          delaySeconds: filmPollDelay(response.retryAfterMs),
        })
        .catch((error: unknown) =>
          this.logger.warn(
            `Chart film ready notification not queued: ${
              (error as Error)?.message ?? String(error)
            }`,
          ),
        );
    }
    return response;
  }
}
