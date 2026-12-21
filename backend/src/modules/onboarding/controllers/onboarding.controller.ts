import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Patch,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators';

import { OnboardingService } from '../services/onboarding.service';
import {
  PreferencesResponseDto,
  BirthPlaceSearchQueryDto,
  CompleteBirthTimeDto,
  BirthPlaceSearchResultDto,
  UpdateOnboardingDto,
  UpdatePreferencesDto,
} from '../dto';
import { BirthPlaceSearchService } from '../services/birth-place-search.service';
import { LegacyBirthTimeService } from '../services/legacy-birth-time.service';
import type {
  OnboardingCheckpointResult,
  OnboardingCompletionResult,
} from '../interfaces';

/**
 * F02 routes: `GET /onboarding/birth-places/search`, `PATCH /onboarding`,
 * `PATCH /onboarding/birth-time` (legacy journal users), and
 * `PATCH /users/me/preferences`
 * (the latter lives here, not in `users`, per
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-api-contract.md
 * — "onboarding module (interpretation style/length only)"). No `@Controller`
 * base prefix since the two routes span two different resource families.
 */
@ApiTags('Onboarding')
@ApiBearerAuth()
@Controller()
@UseGuards(JwtAuthGuard)
export class OnboardingController {
  constructor(
    private readonly onboardingService: OnboardingService,
    private readonly birthPlaceSearch: BirthPlaceSearchService,
    private readonly legacyBirthTime: LegacyBirthTimeService,
  ) {}

  @Get('onboarding/first-glimpse')
  @ApiOperation({
    summary:
      'Read saved localized First Glimpse signatures without generating a reading',
  })
  @ApiResponse({
    status: 200,
    description:
      'Standard API envelope data: { signatures: [{ id, insight, question }] }; empty when no saved chart signatures are available. Uses saved profile language (unsupported languages fall back to English). Read-only and available after onboarding completion.',
    schema: {
      type: 'object',
      properties: {
        success: { type: 'boolean', example: true },
        message: { type: 'string', example: 'OK' },
        data: {
          type: 'object',
          required: ['signatures'],
          properties: {
            signatures: {
              type: 'array',
              items: {
                type: 'object',
                required: ['id', 'insight', 'question'],
                properties: {
                  id: { type: 'string' },
                  insight: { type: 'string' },
                  question: { type: 'string' },
                },
              },
            },
          },
        },
      },
    },
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  getFirstGlimpse(@CurrentUserId() userId: string) {
    return this.onboardingService.getFirstGlimpse(userId);
  }

  @Get('onboarding/birth-places/search')
  @ApiOperation({ summary: 'Search geocoded birthplace candidates' })
  @ApiResponse({
    status: 200,
    description: 'matching birthplace candidates',
    type: BirthPlaceSearchResultDto,
    isArray: true,
  })
  @ApiResponse({ status: 400, description: 'VAL-001 — invalid search query' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 503, description: 'SRV-001 — geocoder unavailable' })
  searchBirthPlaces(
    @Query() query: BirthPlaceSearchQueryDto,
  ): Promise<BirthPlaceSearchResultDto[]> {
    return this.birthPlaceSearch.search(query.q);
  }

  @Patch('onboarding')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Persist one F02 onboarding checkpoint',
  })
  @ApiResponse({
    status: 200,
    description: 'profile through readingLength: canonical standard envelope',
  })
  @ApiResponse({
    status: 200,
    description:
      'consent: raw full auth session with localized chart signatures and Priest questions (empty without a chart)',
  })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — invalid/missing required field',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 403,
    description: 'AUTH-003 — onboarding already completed',
  })
  update(
    @CurrentUserId() userId: string,
    @Body() dto: UpdateOnboardingDto,
  ): Promise<OnboardingCheckpointResult | OnboardingCompletionResult> {
    return this.onboardingService.update(userId, dto);
  }

  @Patch('onboarding/birth-time')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Complete the missing birth time (and place) of a user who already finished onboarding, rebuilding a verified chart and unlocking life_map',
  })
  @ApiResponse({
    status: 200,
    description:
      'canonical user snapshot with has_completed_onboarding=true, access_mode=life_map, birth_time_knowledge=known',
  })
  @ApiResponse({
    status: 400,
    description:
      'VAL-001 — invalid body, partial place group, or stored coordinates still missing',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 409,
    description:
      'RES-002 — onboarding not completed (use PATCH onboarding) or chart already verified',
  })
  @ApiResponse({ status: 500, description: 'SRV-001 — chart rebuild failed' })
  completeBirthTime(
    @CurrentUserId() userId: string,
    @Body() dto: CompleteBirthTimeDto,
  ): Promise<OnboardingCheckpointResult> {
    return this.legacyBirthTime.completeBirthTime(userId, dto);
  }

  @Patch('users/me/preferences')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Change interpretation style/length after onboarding (no IAP check)',
  })
  @ApiResponse({ status: 200, description: 'updated preferences' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  updatePreferences(
    @CurrentUserId() userId: string,
    @Body() dto: UpdatePreferencesDto,
  ): Promise<PreferencesResponseDto> {
    return this.onboardingService.updatePreferences(userId, dto);
  }
}
