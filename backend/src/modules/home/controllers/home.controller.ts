import { Controller, Get, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators';

import { HomeService } from '../services/home.service';

/**
 * F10 home routes (owner-only, JWT-protected).
 *
 *   GET /home                 → hero (summary on 1st visit, transit-news after)
 *   GET /transit-news/latest  → panchanga news (same shape for all users; empty OK)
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
    description: '{ events, aspects, asOf, empty } — empty → {empty:true}',
  })
  async getTransitNewsLatest(@CurrentUserId() userId: string) {
    return this.homeService.getTransitNewsLatest(userId);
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
}
