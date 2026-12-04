import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean, IsInt, Max, Min } from 'class-validator';
import type { SkyEphemerisRequest } from '../interfaces/sky-ephemeris.interface';

import {
  SKY_MAX_UTC_MS,
  SKY_MIN_UTC_MS,
} from '../constants/sky-ephemeris.constants';

export class SkyEphemerisDto implements SkyEphemerisRequest {
  @ApiProperty({
    description: 'Exact instant in Unix epoch milliseconds (UTC).',
    minimum: SKY_MIN_UTC_MS,
    maximum: SKY_MAX_UTC_MS,
  })
  @IsInt({ message: 'VAL-001' })
  @Min(SKY_MIN_UTC_MS, { message: 'VAL-001' })
  @Max(SKY_MAX_UTC_MS, { message: 'VAL-001' })
  atUtcMs!: number;

  @ApiProperty({
    description: 'Include six-hour samples for 14 days around the instant.',
  })
  @IsBoolean({ message: 'VAL-001' })
  includeTimeline!: boolean;
}
