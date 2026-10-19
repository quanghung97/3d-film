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
  /** Present only when supportive and cautions are both arrays. */
  tag?: CalendarDayTag;
};

/** SDK day with `personal` extended by the optional derived `tag`. */
export type PersonalizedCalendarDayDto = Omit<
  PersonalizedCalendarDay,
  'personal'
> & { personal?: PersonalWithTag };

/**
 * Pure classifier: supportive/caution when only that SDK array is nonempty,
 * neutral when both are nonempty or both explicitly empty.
 * Missing/non-array inputs => undefined (no tag); Tara/Chandra are not consulted.
 */
export function classifyCalendarDayTag(
  personal: unknown,
): CalendarDayTag | undefined {
  const p = personal as any;
  const supportive = p?.supportive;
  const cautions = p?.cautions;
  if (!Array.isArray(supportive) || !Array.isArray(cautions)) return undefined;
  if (supportive.length > 0 && cautions.length === 0) {
    return CalendarDayTag.SUPPORTIVE;
  }
  if (supportive.length === 0 && cautions.length > 0) {
    return CalendarDayTag.CAUTION;
  }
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
