import { IsIn } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

import type { SocialProvider } from '../interfaces';

/**
 * DELETE /auth/link/:provider route param — the provider to unlink.
 */
export class ProviderParamDto {
  @ApiProperty({ enum: ['apple', 'google', 'facebook'], example: 'google' })
  @IsIn(['apple', 'google', 'facebook'])
  provider!: SocialProvider;
}
