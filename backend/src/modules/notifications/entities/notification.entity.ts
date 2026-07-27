import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { NotificationType } from '@common/enums';
import { NotificationStatus } from '../enums';

export class Notification extends BaseEntity {
  userId!: string;
  type!: NotificationType;
  title!: string;
  body!: string;
  data?: Record<string, unknown>;
  status!: NotificationStatus;
  readAt?: Date;
  sentAt?: Date;
}

export const notificationSchema = new EntitySchema<Notification, BaseEntity>({
  class: Notification,
  extends: baseEntitySchema,
  tableName: 'notifications',
  indexes: [{ properties: ['userId', 'status', 'createdAt'] }],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    type: { type: 'string' },
    title: { type: 'text' },
    body: { type: 'text' },
    data: { type: 'jsonb', nullable: true },
    status: { type: 'string' },
    readAt: { type: 'Date', fieldName: 'read_at', nullable: true },
    sentAt: { type: 'Date', fieldName: 'sent_at', nullable: true },
  },
});
