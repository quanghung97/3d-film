import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsIn, IsOptional, IsString } from 'class-validator';
import { IsValidTimezone } from '@common/validators';
import type { PersonalizedCalendarDay } from 'public-vedic-sdk';

import { CalendarDayTag } from '../enums';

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

/** SDK personal block plus the optional derived `tag`. */
type PersonalWithTag = PersonalizedCalendarDay['personal'] & {
  /** Present only when both Tara Bala and Chandra Bala were valid. */
  tag?: CalendarDayTag;
};

/** SDK day with `personal` extended by the optional derived `tag`. */
export type PersonalizedCalendarDayDto = Omit<
  PersonalizedCalendarDay,
  'personal'
> & { personal?: PersonalWithTag };

const TARA_NATURES = ['favorable', 'unfavorable', 'neutral'];

/**
 * Pure classifier: supportive iff tara favorable + chandra favorable true,
 * caution iff tara unfavorable + chandra favorable false, neutral for every
 * other valid combination. Missing/unrecognized factor => undefined (no tag).
 */
export function classifyCalendarDayTag(
  personal: unknown,
): CalendarDayTag | undefined {
  const p = personal as any;
  const nature = p?.taraBala?.nature;
  const favorable = p?.chandraBala?.favorable;
  if (typeof nature !== 'string' || !TARA_NATURES.includes(nature)) {
    return undefined;
  }
  if (typeof favorable !== 'boolean') return undefined;
  if (nature === 'favorable' && favorable) return CalendarDayTag.SUPPORTIVE;
  if (nature === 'unfavorable' && !favorable) return CalendarDayTag.CAUTION;
  return CalendarDayTag.NEUTRAL;
}

/** POST /vedic/personalized-calendar response — the SDK
 *  `PersonalizedCalendarResponse` with each day's `personal.tag` added when
 *  derivable. Reuses the SDK `PersonalizedCalendarDay` type (via Omit) rather
 *  than re-declaring its nested shape. */
export class PersonalizedCalendarResponseDto {
  days!: PersonalizedCalendarDayDto[];

  /** Projects the raw SDK response without mutating it. */
  static fromSdk(response: {
    days: PersonalizedCalendarDay[];
  }): PersonalizedCalendarResponseDto {
    return {
      days: response.days.map((day) => {
        if (!day.personal) return { ...day };
        const tag = classifyCalendarDayTag(day.personal);
        return {
          ...day,
          personal: tag ? { ...day.personal, tag } : { ...day.personal },
        };
      }),
    };
  }
}
