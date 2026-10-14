import { Body, Controller, Get, Patch, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { CurrentUserId } from '@common/decorators/current-user.decorator';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { UpdateUserTimezoneDto } from '../dto';
import type { CanonicalUserSnapshot } from '../interfaces';
import { UsersService } from '../services/users.service';

const userMeResponseSchema = {
  type: 'object',
  properties: {
    success: { type: 'boolean', example: true },
    message: { type: 'string', example: 'OK' },
    data: {
      type: 'object',
      description:
        'Canonical user snapshot, including profile and onboarding fields.',
      properties: {
        user_id: { type: 'string', format: 'uuid' },
        timezone: { type: 'string' },
        birth_timezone: { type: 'string', nullable: true },
      },
    },
  },
};

@ApiTags('User')
@ApiBearerAuth()
@Controller('user')
@UseGuards(JwtAuthGuard)
export class UserMeController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me')
  @ApiOperation({ summary: 'Get the authenticated user profile' })
  @ApiResponse({
    status: 200,
    description: 'User profile retrieved',
    schema: userMeResponseSchema,
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  getMe(@CurrentUserId() userId: string): Promise<CanonicalUserSnapshot> {
    return this.usersService.getMe(userId);
  }

  @Patch('me')
  @ApiOperation({ summary: 'Sync the authenticated user device timezone' })
  @ApiResponse({
    status: 200,
    description: 'Device timezone synced; canonical user profile returned',
    schema: userMeResponseSchema,
  })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — invalid timezone or unknown field',
  })
  @ApiResponse({
    status: 401,
    description: 'AUTH-001/AUTH-009 — invalid JWT or inactive account',
  })
  updateTimezone(
    @CurrentUserId() userId: string,
    @Body() dto: UpdateUserTimezoneDto,
  ): Promise<CanonicalUserSnapshot> {
    return this.usersService.updateTimezone(userId, dto);
  }
}
