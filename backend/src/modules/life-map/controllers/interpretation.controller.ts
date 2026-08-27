import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CurrentUserId } from '@common/decorators';
import { PaginatedResponseDto } from '@common/dto';

import { LifeMapService } from '../services/life-map.service';
import { InterpretationQueryDto } from '../dto/interpretation-query.dto';
import { InterpretationDto } from '../dto/interpretation.dto';
import { InterpretationSummaryDto } from '../dto/interpretation-summary.dto';
import { ListInterpretationsQueryDto } from '../dto/list-interpretations-query.dto';
import { InterpretationDomain, TimeScope, LifeMapMode } from '../enums';

/**
 * F05 life-map interpretations routes (owner-only, JWT-protected).
 *
 *   GET /interpretations?domain&scope&date → cached-or-generated interpretation
 */
@ApiTags('Life Map')
@ApiBearerAuth()
@Controller('interpretations')
@UseGuards(JwtAuthGuard)
export class InterpretationController {
  constructor(private readonly lifeMapService: LifeMapService) {}

  @Get()
  @ApiOperation({
    summary:
      'Get a cached-or-generated life-map interpretation for a domain/scope/date',
  })
  @ApiResponse({
    status: 200,
    description: 'interpretation (cached or generated)',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001 / AUTH-003' })
  @ApiResponse({ status: 503, description: 'AI-001 — engine unavailable' })
  async getInterpretation(
    @CurrentUserId() userId: string,
    @Query() query: InterpretationQueryDto,
  ): Promise<InterpretationDto> {
    const interpretation = await this.lifeMapService.getOrGenerate(userId, {
      domain: query.domain ?? InterpretationDomain.SUMMARY,
      scope: query.scope ?? TimeScope.WEEK,
      date: query.date ? new Date(query.date) : new Date(),
      mode: query.mode ?? LifeMapMode.VEDIC,
      personaId: query.personaId,
      language: query.language,
    });
    return InterpretationDto.fromEntity(interpretation);
  }

  @Get('history')
  @ApiOperation({
    summary:
      'List your cached interpretations (history, paginated, optionally filtered by domain) — `content` omitted',
  })
  @ApiResponse({
    status: 200,
    description: 'paginated list of interpretation summaries (no `content`)',
  })
  @ApiResponse({ status: 401, description: 'AUTH-001' })
  async listInterpretations(
    @CurrentUserId() userId: string,
    @Query() query: ListInterpretationsQueryDto,
  ): Promise<PaginatedResponseDto<InterpretationSummaryDto>> {
    return this.lifeMapService.listInterpretations(userId, query);
  }
}
