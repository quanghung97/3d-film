import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import type {
  UpcomingTransitDashaTier,
  UpcomingTransitResonanceMatch,
  UpcomingTransitWhy,
} from 'public-vedic-sdk';

export class UpcomingTransitFactDto {
  @ApiProperty({ example: 'Sun' })
  planet!: string;

  @ApiProperty({ example: 'Virgo' })
  sign!: string;

  @ApiProperty({ example: 6 })
  house!: number;

  @ApiProperty({ example: 'aspect' })
  source!: string;
}

export class UpcomingTransitDashaPeriodDto {
  @ApiProperty({ enum: ['maha', 'antar', 'praty'] })
  tier!: UpcomingTransitDashaTier;

  @ApiProperty({ example: 'Saturn' })
  lord!: string;

  @ApiProperty({ type: [Number], example: [10, 11] })
  governedHouses!: number[];

  @ApiPropertyOptional({ example: 12 })
  occupiedHouse?: number;

  @ApiProperty({ type: [Number], example: [10, 11, 12] })
  activatedHouses!: number[];
}

export class UpcomingTransitMatchDto {
  @ApiProperty({ enum: ['maha', 'antar', 'praty'] })
  tier!: UpcomingTransitDashaTier;

  @ApiProperty({ example: 'Saturn' })
  lord!: string;

  @ApiProperty({ enum: ['direct', 'indirect'] })
  relation!: UpcomingTransitResonanceMatch['relation'];

  @ApiProperty({ example: 'Saturn' })
  planet!: string;

  @ApiProperty({ example: 'Pisces' })
  sign!: string;

  @ApiProperty({ example: 12 })
  house!: number;

  @ApiProperty({ type: [Number], example: [10, 11] })
  governedHouses!: number[];

  @ApiPropertyOptional({ example: 12 })
  occupiedHouse?: number;
}

export class UpcomingTransitHouseThemeDto {
  @ApiProperty({ example: 6 })
  house!: number;

  @ApiProperty({ example: 'illness and poor health' })
  theme!: string;
}

/** Structured chart connections, passed through without losing partner facts. */
export class UpcomingTransitWhyDto {
  @ApiProperty({ type: [UpcomingTransitFactDto] })
  transit!: UpcomingTransitFactDto[];

  @ApiProperty({ type: [UpcomingTransitDashaPeriodDto] })
  dashaPeriods!: UpcomingTransitDashaPeriodDto[];

  @ApiProperty({ type: [UpcomingTransitMatchDto] })
  matches!: UpcomingTransitMatchDto[];

  @ApiPropertyOptional({ type: UpcomingTransitMatchDto })
  primaryMatch?: UpcomingTransitMatchDto;

  @ApiProperty({ type: [UpcomingTransitHouseThemeDto] })
  houseThemes!: UpcomingTransitHouseThemeDto[];

  @ApiProperty({ enum: ['western', 'vedic'] })
  mode!: UpcomingTransitWhy['mode'];
}
