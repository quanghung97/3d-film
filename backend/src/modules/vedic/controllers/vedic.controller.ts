import {
  Body,
  Controller,
  Get,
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

import { VedicGrpcClient } from '../services/vedic-grpc-client.service';
import { CheckCuspDto, CheckCuspResponseDto, PersonaSummaryDto } from '../dto';

/**
 * Raw core-vedic capability pass-throughs (no lifelight business logic —
 * these proxy the engine 1:1). Home for the `listPersonas` catalog and the
 * `checkCusp` birth-time probe today; future unary vedic RPCs
 * (dailyGuidance, muhurta, personalizedCalendar, …) join here when wired.
 */
@ApiTags('Vedic')
@ApiBearerAuth()
@Controller('vedic')
@UseGuards(JwtAuthGuard)
export class VedicController {
  constructor(private readonly vedic: VedicGrpcClient) {}

  @Get('personas')
  @ApiOperation({ summary: 'List the available core-vedic personas' })
  @ApiResponse({
    status: 200,
    description: 'persona catalog',
    type: [PersonaSummaryDto],
  })
  async listPersonas(): Promise<PersonaSummaryDto[]> {
    return this.vedic.listPersonas();
  }

  @Post('check-cusp')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Probe whether a known birth time is ambiguous enough to warrant rectification',
  })
  @ApiResponse({
    status: 200,
    description: 'cusp-proximity result',
    type: CheckCuspResponseDto,
  })
  async checkCusp(@Body() dto: CheckCuspDto): Promise<CheckCuspResponseDto> {
    return this.vedic.checkCusp({
      date: dto.date,
      knownTime: dto.knownTime,
      place: dto.place,
      latitude: dto.latitude,
      longitude: dto.longitude,
      timezone: dto.timezone,
      gender: dto.gender,
      sexualOrientation: dto.sexualOrientation,
      mode: dto.mode,
    });
  }
}
