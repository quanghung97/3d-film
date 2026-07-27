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

  @IsEnum(Language)
  language!: Language;

  @IsOptional()
  @IsString()
  @IsValidTimezone()
  timezone?: string;
}
