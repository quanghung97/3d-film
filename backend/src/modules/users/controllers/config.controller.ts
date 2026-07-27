import { Controller, Get } from '@nestjs/common';
import { ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';

import { UsersService } from '../services/users.service';
import type { AppConfigResult } from '../interfaces';

/**
 * Public bootstrap config — served BEFORE onboarding, so NO JwtAuthGuard.
 */
@ApiTags('Config')
@Controller('config')
export class ConfigController {
  constructor(private readonly usersService: UsersService) {}

  @Get('app')
  @ApiOperation({ summary: 'Public bootstrap config (no auth)' })
  @ApiResponse({
    status: 200,
    description: 'default_language / min_app_version / feature_flags',
  })
  getAppConfig(): AppConfigResult {
    return this.usersService.getAppConfig();
  }
}
