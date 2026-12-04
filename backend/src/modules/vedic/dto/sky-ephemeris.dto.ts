import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean, IsInt, Max, Min } from 'class-validator';
import type { SkyEphemerisRequest } from '../interfaces/sky-ephemeris.interface';

const MIN = Date.UTC(1800, 0, 2);
const MAX = Date.UTC(2400, 0, 1) - 1;

export class SkyEphemerisDto implements SkyEphemerisRequest {
  @ApiProperty({
    description: 'Exact instant in Unix epoch milliseconds (UTC).',
    minimum: MIN,
    maximum: MAX,
  })
  @IsInt({ message: 'VAL-001' })
  @Min(MIN, { message: 'VAL-001' })
  @Max(MAX, { message: 'VAL-001' })
  atUtcMs!: number;

  @ApiProperty({ description: 'Include six-hour samples for 14 days around the instant.' })
  @IsBoolean({ message: 'VAL-001' })
  includeTimeline!: boolean;
}
