import { ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsIn,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';

export class ChartFilmDto {
  @ApiPropertyOptional({
    description:
      'Film language preference. Supported languages are en, es, fr, ja, ko, vi and zh.',
    example: 'ja',
    default: 'en',
  })
  @IsOptional()
  @IsString()
  @MaxLength(35)
  locale?: string;

  @ApiPropertyOptional({ enum: ['vedic', 'western'] })
  @IsOptional()
  @IsIn(['vedic', 'western'])
  mode?: 'vedic' | 'western';

  @ApiPropertyOptional({ default: false })
  @IsOptional()
  @IsBoolean()
  retry?: boolean;

  @ApiPropertyOptional({
    default: false,
    description: 'Send a Film ready notification if this request is pending.',
  })
  @IsOptional()
  @IsBoolean()
  notifyWhenReady?: boolean;
}
