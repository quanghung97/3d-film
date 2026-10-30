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
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators';

import { HomeService } from '../services/home.service';
import {
  TransitNewsAspectsQueryDto,
  TransitNewsAspectsResponseDto,
  TransitNewsEventsQueryDto,
  TransitNewsLatestQueryDto,
  TransitNewsLatestResponseDto,
  LifeMapChartResponseDto,
  LifeMapChartRequestDto,
  UpcomingTransitsResponseDto,
  UpcomingTransitsQueryDto,
} from '../dto';

/**
 * F10 home routes (owner-only, JWT-protected).
 *
 *   GET /home                 → hero (summary on 1st visit, transit-news after)
 *   GET /transit-news/latest  → panchanga news (same shape for all users; empty OK)
 *   GET /home/upcoming-transits → the user's next 30 days of transits (empty OK)
 *   GET /home/tabs            → 6 tab gating flags for the user's tier
 */
@ApiTags('Home')
@ApiBearerAuth()
@Controller()
@UseGuards(JwtAuthGuard)
export class HomeController {
  constructor(private readonly homeService: HomeService) {}

  @Get('home')
  @ApiOperation({
    summary:
      'Home hero — life-map summary on first visit, transit-news afterwards',
  })
  @ApiResponse({
    status: 200,
    description: 'hero payload (summary|transit-news)',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 / AUTH-003' })
  @ApiResponse({ status: 503, description: 'AI-001 — engine unavailable' })
  async getHero(@CurrentUserId() userId: string) {
    return this.homeService.getHero(userId);
  }

  @Get('transit-news/latest')
  @ApiOperation({
    summary: 'Latest panchanga transit-news for the user (empty state is OK)',
  })
  @ApiResponse({
    status: 200,
    type: TransitNewsLatestResponseDto,
    description: '{ events, aspects, asOf, empty } — empty → {empty:true}',
  })
  async getTransitNewsLatest(
    @CurrentUserId() userId: string,
    @Query() query: TransitNewsLatestQueryDto,
  ) {
    return this.homeService.getTransitNewsLatest(userId, query.mode);
  }

  @Get('transit-news/events')
  @ApiOperation({
    summary:
      'Panchanga transit-news EVENTS for the user (event-scoped filters)',
  })
  @ApiResponse({
    status: 200,
    description: '{ events, asOf, empty } — empty → {empty:true}',
  })
  async getTransitNewsEvents(
    @CurrentUserId() userId: string,
    @Query() query: TransitNewsEventsQueryDto,
  ) {
    return this.homeService.getTransitNewsEvents(userId, query);
  }

  @Get('transit-news/aspects')
  @ApiOperation({
    summary:
      'Panchanga transit-news ASPECTS for the user (aspect-scoped filters)',
  })
  @ApiResponse({
    status: 200,
    type: TransitNewsAspectsResponseDto,
    description: '{ aspects, asOf, empty } — empty → {empty:true}',
  })
  async getTransitNewsAspects(
    @CurrentUserId() userId: string,
    @Query() query: TransitNewsAspectsQueryDto,
  ) {
    return this.homeService.getTransitNewsAspects(userId, query);
  }

  @Get('home/upcoming-transits')
  @ApiOperation({
    summary:
      "The user's upcoming transits for the next 30 days (at most 20, LLM-free)",
  })
  @ApiResponse({
    status: 200,
    type: UpcomingTransitsResponseDto,
    description:
      '{ cards, asOf, empty } — no partner chart yet or no transits → {cards: [], empty: true}',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 503, description: 'AI-001 — engine unavailable' })
  getUpcomingTransits(
    @CurrentUserId() userId: string,
    @Query() query: UpcomingTransitsQueryDto,
  ): Promise<UpcomingTransitsResponseDto> {
    return this.homeService.getUpcomingTransits(userId, query.language);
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
