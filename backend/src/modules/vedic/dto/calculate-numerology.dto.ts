import { Transform } from 'class-transformer';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  Matches,
  Max,
  Min,
} from 'class-validator';
import type {
  CalculateNumerologyInput,
  NumerologyLanguage,
  NumerologyMode,
} from '../interfaces';

/** POST /vedic/numerology — birth date and an optional Latin-normalized name. */
export class CalculateNumerologyDto implements CalculateNumerologyInput {
  @ApiProperty({ example: 23, minimum: 1, maximum: 31 })
  @IsInt({ message: 'VAL-001' })
  @Min(1, { message: 'VAL-001' })
  @Max(31, { message: 'VAL-001' })
  day!: number;

  @ApiProperty({ example: 8, minimum: 1, maximum: 12 })
  @IsInt({ message: 'VAL-001' })
  @Min(1, { message: 'VAL-001' })
  @Max(12, { message: 'VAL-001' })
  month!: number;

  @ApiProperty({ example: 1989, minimum: 1900, maximum: 2100 })
  @IsInt({ message: 'VAL-001' })
  @Min(1900, { message: 'VAL-001' })
  @Max(2100, { message: 'VAL-001' })
  year!: number;

  @ApiPropertyOptional({
    type: String,
    nullable: true,
    example: 'Đặng Thị Hồng',
    description:
      'Vietnamese accents are normalized to Latin for Core. Omitted, null or blank names omit the name reading; remaining non-Latin characters are rejected.',
  })
  @Transform(({ value }: { value: unknown }) => {
    if (typeof value !== 'string') return value;
    const trimmed = value.trim();
    if (!trimmed) return undefined;
    return trimmed
      .normalize('NFD')
      .replace(/\p{M}/gu, '')
      .replace(/Đ/g, 'D')
      .replace(/đ/g, 'd');
  })
  @IsOptional()
  @IsString({ message: 'VAL-001' })
  @Matches(/^(?=.*[A-Za-z])[A-Za-z\s'-]+$/, { message: 'VAL-001' })
  fullName?: string | null;

  @ApiPropertyOptional({ enum: ['vedic', 'western'], default: 'vedic' })
  @IsOptional()
  @IsIn(['vedic', 'western'], { message: 'VAL-001' })
  mode?: NumerologyMode | null;

  @ApiPropertyOptional({
    enum: ['en', 'vi'],
    default: 'en',
    description: 'Numerology content language; independent of Accept-Language.',
  })
  @IsOptional()
  @IsIn(['en', 'vi'], { message: 'VAL-001' })
  language?: NumerologyLanguage | null;
}
