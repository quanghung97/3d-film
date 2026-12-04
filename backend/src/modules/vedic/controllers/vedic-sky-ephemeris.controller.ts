import { Body, Controller, HttpCode, HttpStatus, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { SkyEphemerisDto } from '../dto';
import type { SkyEphemeris } from '../interfaces';
import { VedicRestClient } from '../services/vedic-rest-client.service';

@ApiTags('Vedic')
@ApiBearerAuth()
@Controller('vedic')
@UseGuards(JwtAuthGuard)
export class VedicSkyEphemerisController {
  constructor(private readonly vedic: VedicRestClient) {}

  @Post('sky-ephemeris')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'Fetch geocentric Lahiri positions for Film' })
  @ApiResponse({ status: 200, description: 'UTC positions for one or more instants' })
  @ApiResponse({ status: 400, description: 'Invalid instant or timeline flag' })
  @ApiResponse({ status: 401, description: 'App user authentication required' })
  @ApiResponse({ status: 429, description: 'Rate limit exceeded' })
  @ApiResponse({ status: 502, description: 'Unexpected Core Vedic response' })
  @ApiResponse({ status: 503, description: 'Ephemeris data unavailable' })
  @ApiResponse({ status: 504, description: 'Core Vedic request timed out' })
  read(@Body() { atUtcMs, includeTimeline }: SkyEphemerisDto): Promise<SkyEphemeris> {
    return this.vedic.readSkyEphemeris({ atUtcMs, includeTimeline });
  }
}
