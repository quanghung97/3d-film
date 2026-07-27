import { IsEnum, IsNotEmpty, IsString } from 'class-validator';

import { DevicePlatform } from '../enums';

export class RegisterDeviceTokenDto {
  @IsString()
  @IsNotEmpty()
  token!: string;

  @IsEnum(DevicePlatform)
  platform!: DevicePlatform;
}
