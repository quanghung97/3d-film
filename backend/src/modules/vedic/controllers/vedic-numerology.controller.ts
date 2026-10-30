import {
  Body,
  Controller,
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
import { AppException } from '@common/exceptions';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CalculateNumerologyDto } from '../dto';
import type { NumerologyResult } from '../interfaces';
import {
  VedicRestClient,
  VedicRestError,
} from '../services/vedic-rest-client.service';

@ApiTags('Vedic')
@ApiBearerAuth()
@Controller('vedic')
@UseGuards(JwtAuthGuard)
export class VedicNumerologyController {
  constructor(private readonly vedic: VedicRestClient) {}

  @Post('numerology')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Calculate localized Numerology with an optional name',
  })
  @ApiResponse({
    status: 200,
    description:
      'Localized birth, life and weekday sections; name is present only when supplied.',
  })
  @ApiResponse({
    status: 400,
    description: 'VAL-001 — invalid birth date, name, mode or language',
  })
  @ApiResponse({ status: 401, description: 'App user authentication required' })
  @ApiResponse({
    status: 429,
    description: 'QUOTA-001 — partner rate limit exceeded',
  })
  @ApiResponse({
    status: 502,
    description: 'SRV-001 — core-vedic request failed',
  })
  @ApiResponse({
    status: 504,
    description: 'SRV-001 — core-vedic request timed out',
  })
  async calculateNumerology(
    @Body() dto: CalculateNumerologyDto,
  ): Promise<NumerologyResult> {
    try {
      return await this.vedic.calculateNumerology({
        day: dto.day,
        month: dto.month,
        year: dto.year,
        mode: dto.mode ?? 'vedic',
        language: dto.language ?? 'en',
        ...(dto.fullName ? { fullName: dto.fullName } : {}),
      });
    } catch (error) {
      if (!(error instanceof VedicRestError)) throw error;
      if (error.status === 400) throw new AppException('VAL-001', 400);
      if (error.status === 429) throw new AppException('QUOTA-001', 429);
      throw new AppException('SRV-001', error.status === 504 ? 504 : 502);
    }
  }
}
