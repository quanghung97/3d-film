import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsIn, IsISO8601, IsOptional } from 'class-validator';
import { Language } from '@common/enums';
import type { ComputePratyantardashaInput } from '../interfaces';

/** POST /vedic/pratyantardasha — tier-3 periods calculated by core-vedic. */
export class PratyantardashaDto implements ComputePratyantardashaInput {
  @ApiProperty({ example: 'Mercury' })
  @IsIn(
    [
      'Sun',
      'Moon',
      'Mars',
      'Mercury',
      'Jupiter',
      'Venus',
      'Saturn',
      'Rahu',
      'Ketu',
      'North Node',
      'South Node',
    ],
    { message: 'VAL-001' },
  )
  antarPlanet!: string;

  @ApiProperty({
    example: '2026-05-09',
    description:
      'Start of the Antardasha from chartResult; ISO date or instant.',
  })
  @IsISO8601({ strict: true }, { message: 'VAL-001' })
  antarStartDate!: string;

  @ApiProperty({
    example: '2028-08-14',
    description: 'End of the Antardasha, strictly after its start.',
  })
  @IsISO8601({ strict: true }, { message: 'VAL-001' })
  antarEndDate!: string;

  @ApiPropertyOptional({
    enum: ['vedic', 'western'],
    description:
      'Uses the saved chart mode when available; defaults to vedic for legacy calculations without a chart. Western output uses North Node / South Node.',
  })
  @IsOptional()
  @IsIn(['vedic', 'western'], { message: 'VAL-001' })
  mode?: 'vedic' | 'western';

  @ApiPropertyOptional({
    enum: Language,
    description:
      'Period meanings language; defaults to the saved account language.',
  })
  @IsOptional()
  @IsEnum(Language, { message: 'VAL-001' })
  language?: Language;
}
