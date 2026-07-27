import {
  Body,
  Controller,
  Delete,
  HttpCode,
  HttpStatus,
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
import { CurrentUserId } from '@common/decorators/current-user.decorator';
import { UsersService } from '../services/users.service';
import type { DeleteAccountResult, OnboardingResult } from '../interfaces';
import { OnboardingDto } from '../dto';

@ApiTags('Users')
@ApiBearerAuth()
@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Post('onboarding')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Persist the user profile after MH03 self concept' })
  @ApiResponse({ status: 200, description: 'onboarding_saved + profile_id' })
  @ApiResponse({
    status: 400,
    description: 'VAL-004 — self_description invalid',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 500, description: 'SRV-001 — DB transaction failed' })
  onboarding(
    @CurrentUserId() userId: string,
    @Body() dto: OnboardingDto,
  ): Promise<OnboardingResult> {
    return this.usersService.onboarding(userId, dto);
  }

  @Delete('me')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Soft-delete the account (30-day window)' })
  @ApiResponse({ status: 200, description: 'account_deleted' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  deleteAccount(@CurrentUserId() userId: string): Promise<DeleteAccountResult> {
    return this.usersService.deleteAccount(userId);
  }
}
