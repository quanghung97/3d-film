import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsDateString,
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Matches,
} from 'class-validator';

/** POST /vedic/check-cusp body — a birth-time ambiguity probe proxied to the
 *  core-vedic `CheckCusp` RPC (LLM-free, no session state). Mirrors the
 *  SDK `CheckCuspRequest` union-typed fields so the payload forwards
 *  verbatim. */
export class CheckCuspDto {
  @ApiProperty({ example: '1990-05-15' })
  @IsDateString()
  date!: string;

  @ApiProperty({
    example: '14:30:00',
    description: 'Known birth time in HH:MM:SS (required by the engine).',
  })
  @Matches(/^([01]\d|2[0-3]):[0-5]\d:[0-5]\d$/, {
    message: 'knownTime must be in HH:MM:SS format',
  })
  knownTime!: string;

  @ApiProperty({ example: 'Hanoi, Vietnam' })
  @IsString()
  @IsNotEmpty()
  place!: string;

  @ApiPropertyOptional({ example: 21.0285 })
  @IsOptional()
  @IsNumber()
  latitude?: number;

  @ApiPropertyOptional({ example: 105.8542 })
  @IsOptional()
  @IsNumber()
  longitude?: number;

  @ApiPropertyOptional({ example: 'Asia/Ho_Chi_Minh' })
  @IsOptional()
  @IsString()
  timezone?: string;

  @ApiProperty({ enum: ['male', 'female', 'other'] })
  @IsIn(['male', 'female', 'other'])
  gender!: 'male' | 'female' | 'other';

  @ApiPropertyOptional({
    enum: ['gay', 'lesbian', 'bisexual', 'pansexual', 'asexual', 'other'],
    description: 'Only meaningful when gender is "other".',
  })
  @IsOptional()
  @IsIn(['gay', 'lesbian', 'bisexual', 'pansexual', 'asexual', 'other'])
  sexualOrientation?:
    | 'gay'
    | 'lesbian'
    | 'bisexual'
    | 'pansexual'
    | 'asexual'
    | 'other';

  @ApiPropertyOptional({ enum: ['vedic', 'western'], example: 'vedic' })
  @IsOptional()
  @IsIn(['vedic', 'western'])
  mode?: 'vedic' | 'western';
}

/** POST /vedic/check-cusp response — verbatim mirror of the SDK
 *  `CheckCuspResponse`. */
export class CheckCuspResponseDto {
  @ApiProperty({
    example: true,
    description: 'true = ambiguous birth time, rectification recommended.',
  })
  needsQa!: boolean;

  @ApiProperty({
    example: 'Aries',
    description: 'Set when needsQa=false (resolved).',
  })
  ascSign!: string;

  @ApiProperty({
    example: 'Very High',
    description: "'Very High' when needsQa=false; empty when needsQa=true.",
  })
  confidenceTier!: string;
}
