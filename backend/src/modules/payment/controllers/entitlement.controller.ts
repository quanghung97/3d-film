import { Controller, Get, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators';

import { EntitlementTicketService } from '../services/entitlement-ticket.service';
import type { EntitlementTicketDto } from '../dto';

@ApiTags('Entitlement')
@Controller('entitlement')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth()
export class EntitlementController {
  constructor(
    private readonly entitlementTicketService: EntitlementTicketService,
  ) {}

  @Get('ticket')
  @ApiOperation({
    summary: 'Get a freshly signed offline-verifiable entitlement ticket',
  })
  @ApiResponse({
    status: 200,
    description: 'ticket — compact ES256 JWS (tier: pro/free)',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 500,
    description: 'PAY-010 — entitlement signing unavailable',
  })
  async getTicket(
    @CurrentUserId() userId: string,
  ): Promise<EntitlementTicketDto> {
    const ticket = await this.entitlementTicketService.mintTicket(userId);
    return { ticket };
  }
}
