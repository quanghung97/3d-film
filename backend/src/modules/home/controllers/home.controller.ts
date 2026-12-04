import {
  Body,
  Controller,
  Get,
  HttpCode,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiBody,
  ApiExtraModels,
  ApiOperation,
  ApiResponse,
  ApiTags,
  getSchemaPath,
} from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators';

import { HomeService } from '../services/home.service';
import {
  FilmUpcomingResponseDto,
  LifeMapChartResponseDto,
  LifeMapChartRequestDto,
  UpcomingTransitsResponseDto,
  UpcomingTransitsQueryDto,
} from '../dto';

/**
 * F10 home routes (owner-only, JWT-protected).
 *
 *   GET /home/upcoming-transits → the user's next 30 days of transits (empty OK)
 *   GET /home/tabs            → 6 tab gating flags for the user's tier
 */
@ApiTags('Home')
@ApiBearerAuth()
@Controller()
@UseGuards(JwtAuthGuard)
export class HomeController {
  constructor(private readonly homeService: HomeService) {}

  @Get('home/upcoming-transits')
  @ApiExtraModels(UpcomingTransitsResponseDto, FilmUpcomingResponseDto)
  @ApiOperation({
    summary:
      "The user's upcoming transits for the next 30 days (at most 20, LLM-free)",
  })
  @ApiResponse({
    status: 200,
    schema: {
      anyOf: [
        { $ref: getSchemaPath(UpcomingTransitsResponseDto) },
        { $ref: getSchemaPath(FilmUpcomingResponseDto) },
      ],
    },
    description:
      'Home returns { cards, asOf, empty }. With atUtcMs the response contains Rework cards and one exact sky sample.',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 503, description: 'AI-001 — engine unavailable' })
  getUpcomingTransits(
    @CurrentUserId() userId: string,
    @Query() query: UpcomingTransitsQueryDto,
  ): Promise<UpcomingTransitsResponseDto | FilmUpcomingResponseDto> {
    return query.atUtcMs === undefined
      ? this.homeService.getUpcomingTransits(userId, query.language)
      : this.homeService.getFilmUpcomingTransits(userId, query.atUtcMs, query.language);
  }

  @Get('home/tabs')
  @ApiOperation({
    summary:
      'Tab gating for the user tier (Free locks all but summary + interest)',
  })
  @ApiResponse({ status: 200, description: 'array of { key, locked }' })
  async getTabs(@CurrentUserId() userId: string) {
    return this.homeService.getTabs(userId);
  }

  @Get('home/lifemap/chart')
  @ApiOperation({
    summary: "Get the authenticated user's stored Life Map chart",
  })
  @ApiResponse({
    status: 200,
    type: LifeMapChartResponseDto,
    description:
      '{ chartResult, signatures } — localized insight/question pairs; null chart and empty signatures when unavailable',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  getLifeMapChart(
    @CurrentUserId() userId: string,
  ): Promise<LifeMapChartResponseDto> {
    return this.homeService.getLifeMapChart(userId);
  }

  @Post('home/lifemap/chart')
  @HttpCode(200)
  @ApiBody({ type: LifeMapChartRequestDto, required: false })
  @ApiOperation({
    summary:
      "Query the authenticated user's chart using body language and mode",
  })
  @ApiResponse({ status: 200, type: LifeMapChartResponseDto })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — invalid language or chart mode mismatch',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 503, description: 'AI-001 — Core unavailable' })
  queryLifeMapChart(
    @CurrentUserId() userId: string,
    @Body() dto: LifeMapChartRequestDto = {},
  ): Promise<LifeMapChartResponseDto> {
    return this.homeService.getLifeMapChart(userId, dto.language, dto.mode);
  }

  @Post('home/lifemap/chart/sync')
  @HttpCode(200)
  @ApiBody({ type: LifeMapChartRequestDto, required: false })
  @ApiOperation({
    summary: "Sync the authenticated user's chart and signatures from Core",
  })
  @ApiResponse({
    status: 200,
    type: LifeMapChartResponseDto,
    description: 'The saved complete chart and localized signatures',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — invalid language or chart mode mismatch',
  })
  @ApiResponse({ status: 404, description: 'RES-001 — no bootstrapped chart' })
  @ApiResponse({
    status: 409,
    description: 'RES-002 — chart reference changed during sync; retry',
  })
  @ApiResponse({
    status: 503,
    description: 'AI-001 — Core unavailable or signatures not yet supported',
  })
  syncLifeMapChart(
    @CurrentUserId() userId: string,
    @Body() dto: LifeMapChartRequestDto = {},
  ): Promise<LifeMapChartResponseDto> {
    return this.homeService.syncLifeMapChart(userId, dto.language, dto.mode);
  }
}
