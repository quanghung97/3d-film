import {
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Patch,
  Post,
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
  CompleteOnboardingDto,
  OnboardingResponseDto,
  PreferencesResponseDto,
  UpdatePreferencesDto,
} from '../dto';

/**
 * F02 routes: `POST /onboarding/complete` and `PATCH /users/me/preferences`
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
  constructor(private readonly onboardingService: OnboardingService) {}

  @Post('onboarding/complete')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Complete F02 onboarding: profile + birth data + interests + consents',
  })
  @ApiResponse({
    status: 200,
    description: 'onboarding_completed + access_mode',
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
  complete(
    @CurrentUserId() userId: string,
    @Body() dto: CompleteOnboardingDto,
  ): Promise<OnboardingResponseDto> {
    return this.onboardingService.complete(userId, dto);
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
