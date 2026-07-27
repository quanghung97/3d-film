import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { Throttle, seconds } from '@nestjs/throttler';
import { ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';

import type { SocialAuthResult } from '../interfaces';
import { AuthService } from '../services/auth.service';
import { SocialAuthDto } from '../dto';

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  // Public route — no JwtAuthGuard. Stricter per-IP limit on sign-in (QUOTA-001).
  @Post('social')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 5, ttl: seconds(60) } })
  @ApiOperation({ summary: 'Mobile social sign-in (Apple/Google/Facebook)' })
  @ApiResponse({
    status: 200,
    description: 'JWT issued; user created or loaded',
  })
  @ApiResponse({ status: 401, description: 'AUTH-005 — invalid/expired token' })
  @ApiResponse({
    status: 409,
    description: 'AUTH-002 — email linked to another provider',
  })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — invalid request payload',
  })
  @ApiResponse({ status: 429, description: 'QUOTA-001 — rate limit exceeded' })
  social(@Body() dto: SocialAuthDto): Promise<SocialAuthResult> {
    return this.authService.social(dto);
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: seconds(60) } })
  @ApiOperation({ summary: 'Refresh access token' })
  @ApiResponse({ status: 200, description: 'New tokens issued' })
  @ApiResponse({
    status: 401,
    description: 'AUTH-006 — invalid/expired refresh token',
  })
  refresh(
    @Body('refresh_token') refreshToken: string,
  ): Promise<SocialAuthResult> {
    return this.authService.refresh(refreshToken);
  }
}
