import { ApiProperty } from '@nestjs/swagger';
import { Matches } from 'class-validator';

/** GET /journal/calendar — the month whose journal markers to read. */
export class CalendarMonthQueryDto {
  @ApiProperty({
    description: 'Month to read, YYYY-MM (resolved in the user timezone)',
    example: '2026-10',
  })
  @Matches(/^\d{4}-(0[1-9]|1[0-2])$/, { message: 'month must be YYYY-MM' })
  month!: string;
}
