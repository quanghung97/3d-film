import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Post,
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
import { PaginatedResponseDto } from '@common/dto';

import { AskService } from '../services/ask.service';
import { AskTurnDto } from '../dto/ask-turn.dto';
import { AskTurnPreviewDto } from '../dto/ask-turn-preview.dto';
import { AskTurnIdParamDto } from '../dto/ask-turn-id-param.dto';
import { CreateTurnDto } from '../dto/create-turn.dto';
import { ReportTurnDto } from '../dto/report-turn.dto';
import { ListTurnsQueryDto } from '../dto/list-turns-query.dto';

/**
 * F06 "Ask the Vedas" routes (owner-only, JWT-protected).
 *
 *   POST   /ask/turns            → 202, reserve quota + dispatch reply job
 *   GET    /ask/turns            → paginated list (answer hidden until opened)
 *   POST   /ask/turns/:id/open   → reveal the answer
 *   POST   /ask/turns/:id/report → file a report (REQ-ASK-004)
 */
@ApiTags('Ask')
@ApiBearerAuth()
@Controller('ask')
@UseGuards(JwtAuthGuard)
export class AskController {
  constructor(private readonly askService: AskService) {}

  @Post('turns')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiOperation({
    summary: 'Ask a question (reserves ask-daily quota, queues reply)',
  })
  @ApiResponse({ status: 202, description: 'accepted — turn queued for reply' })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — empty or >500-char question',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({
    status: 402,
    description: 'QUOTA-001 — ask-daily quota exhausted',
  })
  async sendAsk(
    @CurrentUserId() userId: string,
    @Body() dto: CreateTurnDto,
  ): Promise<AskTurnDto> {
    return this.askService.sendAsk(userId, dto);
  }

  @Get('turns')
  @ApiOperation({
    summary:
      'List your ask turns from the last 30 days with a compact answer preview',
  })
  @ApiResponse({ status: 200, description: 'paginated list of ask turns' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  async listTurns(
    @CurrentUserId() userId: string,
    @Query() query: ListTurnsQueryDto,
  ): Promise<PaginatedResponseDto<AskTurnPreviewDto>> {
    return this.askService.listTurns(userId, query);
  }

  @Post('turns/:id/open')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Open the envelope and reveal a turn answer' })
  @ApiResponse({ status: 200, description: 'answer revealed' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 404, description: 'turn not found / not owned' })
  async openEnvelope(
    @CurrentUserId() userId: string,
    @Param() { id }: AskTurnIdParamDto,
  ): Promise<AskTurnDto> {
    return this.askService.openEnvelope(userId, id);
  }

  @Post('turns/:id/report')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Report an ask turn (REQ-ASK-004)' })
  @ApiResponse({ status: 201, description: 'report filed' })
  @ApiResponse({ status: 401, description: 'AUTH-001 — invalid JWT' })
  @ApiResponse({ status: 404, description: 'turn not found / not owned' })
  async report(
    @CurrentUserId() userId: string,
    @Param() { id }: AskTurnIdParamDto,
    @Body() dto: ReportTurnDto,
  ) {
    return this.askService.report(userId, id, dto);
  }
}
