import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean } from 'class-validator';

/** PATCH /notifications/preferences request body. */
export class UpdateNotificationPreferencesDto {
  @ApiProperty({
    description: 'Enable or disable push delivery for this account.',
    example: false,
  })
  @IsBoolean()
  push_notifications_enabled!: boolean;
}
