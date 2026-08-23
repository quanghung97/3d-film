import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsIn,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';
import type { PersonaId } from 'public-vedic-sdk';
import { ASK_QUESTION_MAX } from '../constants';

/** Valid persona voices — mirrors the SDK `PersonaId` union (the `listPersonas`
 *  catalog). Used to validate `personaId` so only engine-recognized voices pass. */
export const PERSONA_IDS: PersonaId[] = [
  'digital-soulmate',
  'classical-jyotishi',
  'practical-coach',
  'poetic-storyteller',
  'warm-friend',
  'beginner-friendly',
  'astro-mentor',
];

/** Valid LLM response languages — mirrors core-vedic `LLM_LANGUAGE_NAMES` keys
 *  (the source of truth lives in core-vedic's `language.enum.ts`; the SDK does
 *  not export it). Used to validate `language` so only engine-recognized ISO
 *  codes reach the engine. The engine resolves these to full names via
 *  `resolveLanguageName` for the prompt locale. */
export const LLM_LANGUAGE_CODES: string[] = [
  'vi',
  'en',
  'es',
  'zh',
  'fr',
  'de',
  'pt',
  'ja',
  'ko',
  'ru',
  'it',
  'ar',
  'hi',
  'th',
  'id',
  'nl',
  'pl',
  'tr',
];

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

  // Personal-agent voice. core-vedic's ChatRequest `personaId` falls back to
  // "digital-soulmate" when unrecognized/empty; we validate against the known
  // catalog so only engine-recognized voices reach the engine. The reply job
  // defaults to 'digital-soulmate' when the client omits it.
  @ApiPropertyOptional({
    enum: PERSONA_IDS,
    description: 'persona voice for the answer (defaults to digital-soulmate)',
  })
  @IsOptional()
  @IsIn(PERSONA_IDS)
  personaId?: PersonaId;

  // LLM response language. core-vedic's ChatRequest `language` is an ISO-639-1
  // code (free string the engine resolves via `resolveLanguageName`); we validate
  // against the known LLM code catalog so only engine-recognized codes reach the
  // engine. Omitted → the reply job falls back to `user.language`.
  @ApiPropertyOptional({
    enum: LLM_LANGUAGE_CODES,
    description:
      'response language for the answer (defaults to the user profile language)',
  })
  @IsOptional()
  @IsIn(LLM_LANGUAGE_CODES)
  language?: string;
}
