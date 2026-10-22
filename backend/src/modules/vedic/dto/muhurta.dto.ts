import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsDateString,
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  ValidateIf,
} from 'class-validator';
import { IsValidTimezone } from '@common/validators';
import type { MuhurtaWindow } from 'public-vedic-sdk';

/**
 * POST /vedic/muhurta body — forwarded to the core-vedic `Muhurta` RPC.
 * `customerId` is resolved server-side from the authenticated user; the
 * remaining fields are the single day, the purpose key, and the caller's
 * current location. When both coordinates are omitted, the backend uses
 * the authenticated user's saved birth location.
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

  @ApiPropertyOptional({
    example: 21.0285,
    description:
      'Current latitude; omit both coordinates to use the saved birth location.',
  })
  @ValidateIf(
    (dto: MuhurtaDto) =>
      dto.currentLatitude !== undefined || dto.currentLongitude !== undefined,
  )
  @IsNumber()
  currentLatitude?: number;

  @ApiPropertyOptional({
    example: 105.8542,
    description:
      'Current longitude; omit both coordinates to use the saved birth location.',
  })
  @ValidateIf(
    (dto: MuhurtaDto) =>
      dto.currentLatitude !== undefined || dto.currentLongitude !== undefined,
  )
  @IsNumber()
  currentLongitude?: number;
}

/** POST /vedic/muhurta response — verbatim mirror of the SDK `MuhurtaResponse`. */
export class MuhurtaResponseDto {
  available!: boolean;

  windows!: MuhurtaWindow[];

  /** HH:mm, local to `currentTimezone`. */
  sunriseTime!: string;

  /** HH:mm, local to `currentTimezone`. */
  sunsetTime!: string;

  /** Exact ISO 8601 solar instants with local offsets; absent from older servers. */
  sunriseAt?: string;

  sunsetAt?: string;
}
