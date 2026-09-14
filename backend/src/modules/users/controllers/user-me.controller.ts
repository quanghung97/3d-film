import { Controller, Get, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { CurrentUserId } from '@common/decorators/current-user.decorator';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import type { CanonicalUserSnapshot } from '../interfaces';
import { UsersService } from '../services/users.service';

@ApiTags('User')
@ApiBearerAuth()
@Controller('user')
@UseGuards(JwtAuthGuard)
export class UserMeController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  @ApiOperation({ summary: 'Get the authenticated user profile' })
  @ApiResponse({ status: 200, description: 'User profile retrieved' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  getMe(@CurrentUserId() userId: string): Promise<CanonicalUserSnapshot> {
    return this.usersService.getMe(userId);
  }
}
