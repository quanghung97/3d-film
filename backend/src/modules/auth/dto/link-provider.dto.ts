import { IsIn, IsNotEmpty, IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

import type { SocialProvider } from '../interfaces';

/**
 * POST /auth/link request body — link an additional social provider to the
 * already-signed-in account. The server verifies `id_token` and attaches the
 * resulting (provider, subject) identity to the current user.
 */
export class LinkProviderDto {
  @ApiProperty({ enum: ['apple', 'google', 'facebook'], example: 'google' })
  @IsIn(['apple', 'google', 'facebook'])
  provider!: SocialProvider;

  @ApiProperty({ example: 'provider-id-token' })
  @IsString()
  @IsNotEmpty()
  id_token!: string;
}
