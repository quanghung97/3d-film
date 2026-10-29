import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsDateString,
  IsEnum,
  IsIn,
  IsNotEmpty,
  IsOptional,
} from 'class-validator';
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

/** REST/SSE query. Each domain reuses its original reading for the current chart. */
export class InterpretationQueryDto {
  @ApiPropertyOptional({
    enum: InterpretationDomain,
    description: 'interpretation domain to fetch',
  })
  @IsEnum(InterpretationDomain)
  @IsOptional()
  domain?: InterpretationDomain;

  @ApiPropertyOptional({
    enum: [TimeScope.DAY, TimeScope.WEEK, TimeScope.MONTH, TimeScope.YEAR],
    description:
      'Accepted for legacy clients. Scope/date do not regenerate content; each domain reuses its original chart reading.',
  })
  @IsIn([TimeScope.DAY, TimeScope.WEEK, TimeScope.MONTH, TimeScope.YEAR])
  @IsOptional()
  scope?: TimeScope;

  @ApiPropertyOptional({
    example: '2026-08-22',
    description:
      'ISO date accepted for legacy clients. Scope/date do not regenerate content; each domain reuses its original chart reading.',
  })
  @IsDateString()
  @IsOptional()
  date?: string;

  @ApiPropertyOptional({
    enum: LifeMapMode,
    default: LifeMapMode.WESTERN,
    description:
      'Astrology system for first generation (vedic|western), default western. Every domain keeps its original chart reading across later mode changes.',
  })
  @IsEnum(LifeMapMode)
  @IsOptional()
  mode?: LifeMapMode;

  // Retained for compatibility with clients that send their readingVoice.
  @ApiProperty({
    enum: PERSONA_IDS,
    description:
      'Accepted for compatibility. New readings always use beginner-friendly. Existing all-time topic content keeps its original voice.',
  })
  @IsNotEmpty()
  @IsIn(PERSONA_IDS)
  personaId!: PersonaId;

  // LLM response language. core-vedic's DeepDiveRequest `language` is an ISO-639-1
  // code (free string the engine resolves via `resolveLanguageName`); we validate
  // against the known LLM code catalog so only engine-recognized codes reach the
  // engine. Omitted → `LifeMapService` defaults to `user.language`.
  @ApiPropertyOptional({
    enum: LLM_LANGUAGE_CODES,
    description:
      'Generation language (defaults to the user profile language). Existing all-time topic content keeps its original language.',
  })
  @IsOptional()
  @IsIn(LLM_LANGUAGE_CODES)
  language?: string;
}
