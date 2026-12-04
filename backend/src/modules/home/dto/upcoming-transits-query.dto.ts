import { ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEnum, IsInt, IsOptional, Max, Min } from 'class-validator';
import {
  SKY_MAX_UTC_MS,
  SKY_MIN_UTC_MS,
} from '@/modules/vedic/constants/sky-ephemeris.constants';

import { Language } from '@common/enums';

export class UpcomingTransitsQueryDto {
  @ApiPropertyOptional({
    enum: Language,
    description:
      'App content language. Overrides the saved user language; defaults to the supported saved language, then English.',
  })
  @IsOptional()
  @IsEnum(Language)
  language?: Language;

  @ApiPropertyOptional({
    description:
      'Film time in Unix epoch milliseconds. Returns Rework content and one exact sky sample.',
    minimum: SKY_MIN_UTC_MS,
    maximum: SKY_MAX_UTC_MS,
  })
  @IsOptional()
  @Transform(({ value }) =>
    typeof value === 'string' && /^-?\d+$/.test(value) ? Number(value) : value,
  )
  @IsInt({ message: 'VAL-001' })
  @Min(SKY_MIN_UTC_MS, { message: 'VAL-001' })
  @Max(SKY_MAX_UTC_MS, { message: 'VAL-001' })
  atUtcMs?: number;
}
