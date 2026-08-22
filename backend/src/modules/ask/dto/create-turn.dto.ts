import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';
import { ASK_QUESTION_MAX } from '../constants';

export class CreateTurnDto {
  @ApiProperty({ example: 'What does my chart say about career this month?' })
  @IsString()
  @IsNotEmpty()
  @MaxLength(ASK_QUESTION_MAX)
  question!: string;

  // The subject's CURRENT location (not birth), supplied by the mobile device.
  // core-vedic's Chat requires these on the first turn (explicit-presence);
  // they are persisted on the turn and passed to the partner chat. When the
  // client omits them, the job falls back to the birth coordinates.
  @ApiPropertyOptional({
    example: 21.0285,
    description: 'current latitude (mobile-supplied)',
  })
  @IsOptional()
  @IsNumber()
  currentLatitude?: number;

  @ApiPropertyOptional({
    example: 105.8542,
    description: 'current longitude (mobile-supplied)',
  })
  @IsOptional()
  @IsNumber()
  currentLongitude?: number;

  // Astrology system for the answer. core-vedic's ChatRequest `mode` only
  // accepts `vedic` | `western` (not a case selector). Defaults to `vedic`
  // when the client omits it (matches the prior hardcoded behavior).
  @ApiPropertyOptional({
    enum: ['vedic', 'western'],
    description: 'astrology system for the answer (defaults to vedic)',
  })
  @IsOptional()
  @IsIn(['vedic', 'western'])
  mode?: 'vedic' | 'western';
}
