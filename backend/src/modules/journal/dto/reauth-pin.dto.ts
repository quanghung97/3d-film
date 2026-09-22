import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsNotEmpty, IsString } from 'class-validator';
import type { SocialProvider } from '@/modules/auth/interfaces';

export class ReauthPinDto {
  @ApiProperty({ enum: ['apple', 'google', 'facebook'] })
  @IsIn(['apple', 'google', 'facebook'])
  provider!: SocialProvider;

  @ApiProperty({ description: 'Fresh identity token from the social provider' })
  @IsString()
  @IsNotEmpty()
  id_token!: string;
}
