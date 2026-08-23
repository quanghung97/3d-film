import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsEnum, IsOptional } from 'class-validator';
import { InterpretationDomain, TimeScope, LifeMapMode } from '../enums';

/** Query for `GET /interpretations` — domain + scope + the scope date. */
export class InterpretationQueryDto {
  @ApiPropertyOptional({
    enum: InterpretationDomain,
    description: 'interpretation domain to fetch',
  })
  @IsEnum(InterpretationDomain)
  @IsOptional()
  domain?: InterpretationDomain;

  @ApiPropertyOptional({
    enum: TimeScope,
    description: 'time horizon (day|week|month|year)',
  })
  @IsEnum(TimeScope)
  @IsOptional()
  scope?: TimeScope;

  @ApiPropertyOptional({
    example: '2026-08-22',
    description: 'ISO date the interpretation applies to (local to user tz)',
  })
  @IsDateString()
  @IsOptional()
  date?: string;

  @ApiPropertyOptional({
    enum: LifeMapMode,
    description:
      'astrology-system axis the deep-dive runs under (vedic|western)',
  })
  @IsEnum(LifeMapMode)
  @IsOptional()
  mode?: LifeMapMode;
}
