import {
  IsEnum,
  IsIn,
  IsNotEmpty,
  IsOptional,
  IsString,
} from 'class-validator';

import { Language } from '@common/enums';
import { IsValidTimezone } from '@common/validators';
import type { SocialProvider } from '../interfaces';

/**
 * POST /auth/social request body (docs/design/api/auth.md). Mobile sends the
 * provider id_token; the server verifies it. `id_token` keeps its snake_case
 * wire name so the contract matches the spec exactly.
 */
export class SocialAuthDto {
  @IsIn(['apple', 'google', 'facebook'])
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

  @IsEnum(Language)
  language!: Language;

  @IsOptional()
  @IsString()
  @IsValidTimezone()
  timezone?: string;
}
