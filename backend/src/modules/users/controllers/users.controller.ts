import {
  Controller,
  Delete,
  HttpCode,
  HttpStatus,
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
import type { DeleteAccountResult } from '../interfaces';

@ApiTags('Users')
@ApiBearerAuth()
@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Delete('me')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Soft-delete the account (30-day window)' })
  @ApiResponse({ status: 200, description: 'account_deleted' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  deleteAccount(@CurrentUserId() userId: string): Promise<DeleteAccountResult> {
    return this.usersService.deleteAccount(userId);
  }
}
