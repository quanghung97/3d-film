import { ApiProperty } from '@nestjs/swagger';
import { IsEnum, IsNotEmpty, IsString } from 'class-validator';
import { SocialProvider } from '@/modules/auth/enums';

export class ReauthPinDto {
  @ApiProperty({ enum: SocialProvider })
  @IsEnum(SocialProvider)
  provider!: SocialProvider;

  @ApiProperty({ description: 'Fresh identity token from the social provider' })
  @IsString()
  @IsNotEmpty()
  id_token!: string;
}
