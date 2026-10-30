import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsBoolean,
  IsEnum,
  IsNotEmpty,
  IsOptional,
  IsString,
  MaxLength,
} from 'class-validator';

import { Language } from '@common/enums';
import { IsValidTimezone } from '@common/validators';
import { SocialProvider } from '../enums';

/**
 * POST /auth/social request body (docs/design/api/auth.md). Mobile sends the
 * provider id_token; the server verifies it. `id_token` keeps its snake_case
 * wire name so the contract matches the spec exactly.
 */
export class SocialAuthDto {
  @ApiProperty({ enum: SocialProvider, example: SocialProvider.GOOGLE })
  @IsEnum(SocialProvider)
  provider!: SocialProvider;

  @IsString()
  @IsNotEmpty()
  id_token!: string;

  /**
   * One-time provider authorization code (Google `serverAuthCode`, Apple
   * `authorizationCode`). Exchanged server-side for a provider refresh token so
   * the grant can be revoked when the account is deleted — Apple requires this
   * (App Store Review Guideline 5.1.1(v)) and `id_token` cannot supply it.
   *
   * Optional so older clients keep working: without it the identity is simply
   * not revocable later. Never authenticates anything on its own — identity is
   * still established solely by the verified `id_token`.
   */
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  authorization_code?: string;

  /**
   * Display name captured by the client at sign-in, used ONLY as a fallback
   * when the verified identity carries no name of its own. Apple returns
   * `givenName`/`familyName` exclusively on the FIRST authorization and never
   * inside the identity token, so without this an Apple account is created
   * with no name at all.
   *
   * Unverified client input: it never establishes identity, never overwrites a
   * provider-attested name, and never overwrites an existing stored name.
   */
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(255)
  full_name?: string;

  @ApiPropertyOptional({
    description: 'Stable identifier for this app installation',
  })
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(255)
  installationId?: string;

  @ApiPropertyOptional({
    description:
      'Explicit consent to reactivate an account within its 30-day deletion window',
    example: true,
  })
  @IsOptional()
  @IsBoolean()
  reactivate_account?: boolean;

  @IsEnum(Language)
  language!: Language;

  @IsOptional()
  @IsString()
  @IsValidTimezone()
  timezone?: string;
}
