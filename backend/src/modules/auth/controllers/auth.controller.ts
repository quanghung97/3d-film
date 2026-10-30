import {
  Body,
  Controller,
  Delete,
  HttpCode,
  HttpStatus,
  Param,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { Throttle, seconds } from '@nestjs/throttler';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import type { Request } from 'express';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import type {
  SocialAuthResult,
  LinkProviderResult,
  UnlinkProviderResult,
} from '../interfaces';
import { AuthService } from '../services/auth.service';
import {
  SocialAuthDto,
  RefreshDto,
  LinkProviderDto,
  ProviderParamDto,
} from '../dto';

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
    description:
      'AUTH-015 — pending deletion requires explicit reactivate_account=true; ' +
      'error.meta.ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS contains the current ' +
      'effective server configuration as a number, not the saved request deadline. ' +
      'AUTH-011 — deletion is irreversible or the recovery deadline has passed',
  })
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
  refresh(@Body() dto: RefreshDto): Promise<SocialAuthResult> {
    return this.authService.refresh(dto.refresh_token);
  }

  @Post('logout')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Log out the current mobile session' })
  @ApiResponse({ status: 200, description: 'Logout acknowledged' })
  @ApiResponse({ status: 401, description: 'No valid JWT' })
  logout(@Req() req: Request): Promise<void> {
    const sid = (req as Request & { user: { sid?: string } }).user.sid;
    return this.authService.logout(sid);
  }

  // Authenticated route — requires a valid JWT (JwtAuthGuard). Links an extra
  // provider to the signed-in account; the server verifies the id_token.
  @Post('link')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 5, ttl: seconds(60) } })
  @ApiOperation({
    summary: 'Link an additional social provider to the signed-in account',
  })
  @ApiResponse({
    status: 200,
    description: 'Provider linked (or already linked)',
  })
  @ApiResponse({
    status: 401,
    description: 'AUTH-005 — invalid/expired token; or no valid JWT',
  })
  @ApiResponse({
    status: 409,
    description:
      'AUTH-007 — provider already linked to another account; or AUTH-002 — provider email already used by another account',
  })
  link(
    @Req() req: Request,
    @Body() dto: LinkProviderDto,
  ): Promise<LinkProviderResult> {
    const userId = (req as Request & { user: { userId: string } }).user.userId;
    return this.authService.link(userId, dto);
  }

  // Authenticated route — requires a valid JWT. Unlinks one provider; refuses
  // to remove the account's last sign-in method.
  @Delete('link/:provider')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 5, ttl: seconds(60) } })
  @ApiOperation({
    summary: 'Unlink a social provider from the signed-in account',
  })
  @ApiResponse({ status: 200, description: 'Provider unlinked' })
  @ApiResponse({ status: 401, description: 'No valid JWT' })
  @ApiResponse({
    status: 409,
    description: 'AUTH-008 — cannot unlink the last sign-in method',
  })
  unlink(
    @Req() req: Request,
    @Param() { provider }: ProviderParamDto,
  ): Promise<UnlinkProviderResult> {
    const userId = (req as Request & { user: { userId: string } }).user.userId;
    return this.authService.unlink(userId, provider);
  }
}
