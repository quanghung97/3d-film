import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsIn, IsOptional, IsString } from 'class-validator';
import { IsValidTimezone } from '@common/validators';
import type { PersonalizedCalendarDay } from 'public-vedic-sdk';

/**
 * POST /vedic/personalized-calendar body — proxied verbatim to the core-vedic
 * `PersonalizedCalendar` RPC. The `customerId` is resolved server-side from the
 * authenticated user (no raw birth data on the wire); the remaining fields are
 * the requested month range and display options.
 */
export class PersonalizedCalendarDto {
  @ApiProperty({ example: '2026-08-01' })
  @IsDateString()
  from!: string;

  @ApiProperty({ example: '2026-08-31' })
  @IsDateString()
  to!: string;

  @ApiPropertyOptional({ enum: ['vedic', 'western'], example: 'vedic' })
  @IsOptional()
  @IsIn(['vedic', 'western'])
  mode?: 'vedic' | 'western';

  @ApiPropertyOptional({ example: 'vi' })
  @IsOptional()
  @IsString()
  language?: string;

  @ApiPropertyOptional({
    example: 'Asia/Ho_Chi_Minh',
    description: 'Subject current-living timezone; falls back to birth tz.',
  })
  @IsOptional()
  @IsValidTimezone()
  currentTimezone?: string;
}

/** POST /vedic/personalized-calendar response — verbatim mirror of the SDK
 *  `PersonalizedCalendarResponse` (`{ days: PersonalizedCalendarDay[] }`).
 *  Reuses the SDK's `PersonalizedCalendarDay` type rather than re-declaring its
 *  deep nested shape (panchanga / personal / transits / activations / …). */
export class PersonalizedCalendarResponseDto {
  days!: PersonalizedCalendarDay[];
}
