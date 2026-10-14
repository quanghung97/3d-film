import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { NotificationType } from '@common/enums';

/**
 * Notification schedule storage. `time` stores a 'HH:mm' string.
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
