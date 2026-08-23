import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsEnum, IsIn, IsOptional } from 'class-validator';
import type { PersonaId } from 'public-vedic-sdk';
import { InterpretationDomain, TimeScope, LifeMapMode } from '../enums';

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

  // Personal-agent voice. core-vedic's DeepDiveRequest `personaId` falls back to
  // "digital-soulmate" when unrecognized/empty; we validate against the known
  // catalog so only engine-recognized voices reach the engine. When omitted,
  // `LifeMapService` defaults to LIFE_MAP_PERSONA_ID.
  @ApiPropertyOptional({
    enum: PERSONA_IDS,
    description:
      'persona voice for the deep-dive (defaults to digital-soulmate)',
  })
  @IsOptional()
  @IsIn(PERSONA_IDS)
  personaId?: PersonaId;

  // LLM response language. core-vedic's DeepDiveRequest `language` is an ISO-639-1
  // code (free string the engine resolves via `resolveLanguageName`); we validate
  // against the known LLM code catalog so only engine-recognized codes reach the
  // engine. Omitted → `LifeMapService` defaults to `user.language`.
  @ApiPropertyOptional({
    enum: LLM_LANGUAGE_CODES,
    description:
      'response language for the deep-dive (defaults to the user profile language)',
  })
  @IsOptional()
  @IsIn(LLM_LANGUAGE_CODES)
  language?: string;
}
