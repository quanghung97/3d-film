import { IsEnum } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

import { SocialProvider } from '../enums';

/**
 * DELETE /auth/link/:provider route param — the provider to unlink.
 */
export class ProviderParamDto {
  @ApiProperty({ enum: SocialProvider, example: SocialProvider.GOOGLE })
  @IsEnum(SocialProvider)
  provider!: SocialProvider;
}
