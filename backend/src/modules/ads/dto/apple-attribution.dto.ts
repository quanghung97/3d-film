import { ApiProperty } from '@nestjs/swagger';
import { IsBase64, IsString, IsUUID, Length } from 'class-validator';

export class AppleAttributionDto {
  @ApiProperty({ format: 'uuid' })
  @IsUUID('4')
  installationId!: string;

  @ApiProperty({ description: 'Opaque Apple AdServices token' })
  @IsString()
  @Length(1, 8192)
  @IsBase64()
  attributionToken!: string;
}
