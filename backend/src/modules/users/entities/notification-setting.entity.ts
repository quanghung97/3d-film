import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { NotificationType } from '@common/enums';

/**
 * NOTIFICATION_SETTING — 2 rows seeded per new user on social register
 * (07:00 inspirational, 20:00 practice_reminder). `time` is stored as a 'HH:mm'
 * string for simple per-user scheduling.
 */
export class NotificationSetting extends BaseEntity {
  userId!: string;
  type!: NotificationType;
  time!: string;
  enabled = true;
}

export const notificationSettingSchema = new EntitySchema<
  NotificationSetting,
  BaseEntity
>({
  class: NotificationSetting,
  extends: baseEntitySchema,
  tableName: 'notification_settings',
  indexes: [
    {
      properties: ['enabled', 'userId', 'type'],
      name: 'notification_settings_enabled_user_id_type_index',
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    type: { type: 'string' },
    time: { type: 'string' },
    enabled: { type: 'boolean', default: true },
  },
});
