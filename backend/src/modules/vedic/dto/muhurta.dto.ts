import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsDateString,
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
} from 'class-validator';
import { IsValidTimezone } from '@common/validators';
import type { MuhurtaWindow } from 'public-vedic-sdk';

/**
 * POST /vedic/muhurta body — proxied verbatim to the core-vedic `Muhurta` RPC.
 * `customerId` is resolved server-side from the authenticated user; the
 * remaining fields are the single day, the purpose key, and the caller's
 * *current* location (not birth — required).
 */
export class MuhurtaDto {
  @ApiProperty({ example: '2026-08-15' })
  @IsDateString()
  date!: string;

  @ApiProperty({
    example: 'marriage',
    description: 'Key into the engine’s MUHURTA_PURPOSE_MATRIX.',
  })
  @IsString()
  @IsNotEmpty()
  purpose!: string;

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

  @ApiProperty({
    example: 21.0285,
    description: 'Current latitude, not birth.',
  })
  @IsNumber()
  currentLatitude!: number;

  @ApiProperty({
    example: 105.8542,
    description: 'Current longitude, not birth.',
  })
  @IsNumber()
  currentLongitude!: number;
}

/** POST /vedic/muhurta response — verbatim mirror of the SDK `MuhurtaResponse`. */
export class MuhurtaResponseDto {
  available!: boolean;

  windows!: MuhurtaWindow[];

  /** HH:mm, local to `currentTimezone`. */
  sunriseTime!: string;

  /** HH:mm, local to `currentTimezone`. */
  sunsetTime!: string;
}
