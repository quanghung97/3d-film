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
import { CurrentUserId } from '@common/decorators';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';

import { VedicGrpcClient } from '../services/vedic-grpc-client.service';
import {
  CheckCuspDto,
  CheckCuspResponseDto,
  MuhurtaDto,
  MuhurtaResponseDto,
  PersonaSummaryDto,
  PersonalizedCalendarDto,
  PersonalizedCalendarResponseDto,
} from '../dto';

/**
 * Core-vedic capability pass-throughs with authenticated chart and location
 * resolution. Home for the `listPersonas` catalog, the `checkCusp`
 * birth-time probe, and the LLM-free unary RPCs `personalizedCalendar` /
 * `muhurta` (the latter two resolve the subject's `customerId` from the
 * authenticated user via `CustomerChartResolverService`).
 */
@ApiTags('Vedic')
@ApiBearerAuth()
@Controller('vedic')
@UseGuards(JwtAuthGuard)
export class VedicController {
  constructor(
    private readonly vedic: VedicGrpcClient,
    private readonly identity: CustomerChartResolverService,
  ) {}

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
      mode: dto.mode,
    });
  }

  @Post('personalized-calendar')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Day-by-day personalized planet/timing facts for a date range (LLM-free)',
  })
  @ApiResponse({
    status: 200,
    description: 'personalized calendar',
    type: PersonalizedCalendarResponseDto,
  })
  async personalizedCalendar(
    @CurrentUserId() userId: string,
    @Body() dto: PersonalizedCalendarDto,
  ): Promise<PersonalizedCalendarResponseDto> {
    const { customerId, chartId } = await this.identity.getOrHeal(userId);
    const response = await this.vedic.personalizedCalendar({
      customerId,
      chartId,
      from: dto.from,
      to: dto.to,
      mode: dto.mode ?? 'vedic',
      language: dto.language ?? 'vi',
      currentTimezone: dto.currentTimezone,
    });
    return PersonalizedCalendarResponseDto.fromSdk(response);
  }

  @Post('muhurta')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Good/bad timing windows for a single purpose on one day (LLM-free)',
  })
  @ApiResponse({
    status: 200,
    description: 'muhurta windows',
    type: MuhurtaResponseDto,
  })
  async muhurta(
    @CurrentUserId() userId: string,
    @Body() dto: MuhurtaDto,
  ): Promise<MuhurtaResponseDto> {
    const { customerId, chartId } = await this.identity.getOrHeal(userId);
    const location = await this.identity.resolveCurrentLocation(
      userId,
      dto.currentLatitude,
      dto.currentLongitude,
    );
    return this.vedic.muhurta({
      customerId,
      chartId,
      date: dto.date,
      purpose: dto.purpose,
      mode: dto.mode ?? 'western',
      language: dto.language ?? 'vi',
      currentTimezone: dto.currentTimezone,
      ...location,
    });
  }
}
