import { IsEnum, IsNotEmpty, IsOptional, IsString } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

import { SocialProvider } from '../enums';

/**
 * POST /auth/link request body — link an additional social provider to the
 * already-signed-in account. The server verifies `id_token` and attaches the
 * resulting (provider, subject) identity to the current user.
 */
export class LinkProviderDto {
  @ApiProperty({ enum: SocialProvider, example: SocialProvider.GOOGLE })
  @IsEnum(SocialProvider)
  provider!: SocialProvider;

  @ApiProperty({ example: 'provider-id-token' })
  @IsString()
  @IsNotEmpty()
  id_token!: string;

  /**
   * One-time provider authorization code (Google `serverAuthCode`, Apple
   * `authorizationCode`). Exchanged server-side for a provider refresh token so
   * this newly linked grant can be revoked on account deletion. Optional —
   * without it the linked identity is simply not revocable later.
   */
  @ApiPropertyOptional({ example: 'provider-authorization-code' })
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  authorization_code?: string;
}
