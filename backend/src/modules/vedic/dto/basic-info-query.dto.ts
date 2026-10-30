import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import {
  ArrayNotEmpty,
  IsArray,
  IsIn,
  IsInt,
  IsOptional,
  Max,
  Min,
} from 'class-validator';
import { BASIC_INFO_PLANET_IDS } from '../constants';
import type {
  BasicInfoMode,
  BasicInfoPlanetId,
  BasicInfoQuery,
} from '../interfaces';

function parseIds(value: unknown, numeric: boolean): unknown[] {
  const values = Array.isArray(value) ? value : [value];
  return values.flatMap((entry: unknown) => {
    if (typeof entry !== 'string') return [entry];
    return entry.split(',').map((part) => {
      const id = part.trim();
      return numeric && /^\d+$/.test(id) ? Number(id) : id;
    });
  });
}

export class BasicInfoQueryDto {
  @ApiProperty({ enum: ['vedic', 'western'], example: 'vedic' })
  @IsIn(['vedic', 'western'], { message: 'VAL-001' })
  mode!: BasicInfoMode;
}

export class BasicTwelveQueryDto
  extends BasicInfoQueryDto
  implements BasicInfoQuery<number>
{
  @ApiPropertyOptional({
    type: 'array',
    items: { type: 'integer', minimum: 1, maximum: 12 },
    example: [1, 4, 7],
    description: 'CSV or repeated ids; omitted means the complete catalog.',
  })
  @IsOptional()
  @Transform(({ value }) => parseIds(value, true))
  @IsArray({ message: 'VAL-001' })
  @ArrayNotEmpty({ message: 'VAL-001' })
  @IsInt({ each: true, message: 'VAL-001' })
  @Min(1, { each: true, message: 'VAL-001' })
  @Max(12, { each: true, message: 'VAL-001' })
  ids?: number[];
}

export class BasicMansionsQueryDto
  extends BasicInfoQueryDto
  implements BasicInfoQuery<number>
{
  @ApiPropertyOptional({
    type: 'array',
    items: { type: 'integer', minimum: 1, maximum: 27 },
    example: [1, 27],
    description: 'Ashwini = 1 through Revati = 27; CSV or repeated ids.',
  })
  @IsOptional()
  @Transform(({ value }) => parseIds(value, true))
  @IsArray({ message: 'VAL-001' })
  @ArrayNotEmpty({ message: 'VAL-001' })
  @IsInt({ each: true, message: 'VAL-001' })
  @Min(1, { each: true, message: 'VAL-001' })
  @Max(27, { each: true, message: 'VAL-001' })
  ids?: number[];
}

export class BasicPlanetsQueryDto
  extends BasicInfoQueryDto
  implements BasicInfoQuery<BasicInfoPlanetId>
{
  @ApiPropertyOptional({
    type: 'array',
    items: { type: 'string', enum: [...BASIC_INFO_PLANET_IDS] },
    example: ['sun', 'rahu'],
    description: 'Stable planet codes in either mode; CSV or repeated ids.',
  })
  @IsOptional()
  @Transform(({ value }) => parseIds(value, false))
  @IsArray({ message: 'VAL-001' })
  @ArrayNotEmpty({ message: 'VAL-001' })
  @IsIn(BASIC_INFO_PLANET_IDS, { each: true, message: 'VAL-001' })
  ids?: BasicInfoPlanetId[];
}
