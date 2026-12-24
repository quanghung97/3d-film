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
  dedupKey?: string;
  dueAt?: Date;
  nextDispatchAt?: Date | null;
  pushDispatchedAt?: Date;
  pushLeaseToken?: string | null;
  pushLeaseUntil?: Date | null;
}

export const notificationSchema = new EntitySchema<Notification, BaseEntity>({
  class: Notification,
  extends: baseEntitySchema,
  tableName: 'notifications',
  indexes: [
    { properties: ['userId', 'status', 'createdAt'] },
    {
      name: 'notifications_user_id_status_sent_at_created_at_id_index',
      expression:
        'create index "notifications_user_id_status_sent_at_created_at_id_index" on "notifications" ("user_id", "status", "sent_at" desc nulls last, "created_at" desc, "id" asc)',
    },
    {
      name: 'notifications_status_next_dispatch_at_due_at_index',
      properties: ['status', 'nextDispatchAt', 'dueAt'],
      where: '"push_dispatched_at" is null',
    },
  ],
  uniques: [
    {
      name: 'notifications_user_id_dedup_key_unique',
      properties: ['userId', 'dedupKey'],
    },
  ],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    type: { type: 'string' },
    title: { type: 'text' },
    body: { type: 'text' },
    data: { type: 'jsonb', nullable: true },
    status: { type: 'string' },
    readAt: { type: 'Date', fieldName: 'read_at', nullable: true },
    sentAt: { type: 'Date', fieldName: 'sent_at', nullable: true },
    dedupKey: { type: 'text', fieldName: 'dedup_key', nullable: true },
    dueAt: { type: 'timestamptz', fieldName: 'due_at', nullable: true },
    nextDispatchAt: {
      type: 'timestamptz',
      fieldName: 'next_dispatch_at',
      nullable: true,
    },
    pushDispatchedAt: {
      type: 'timestamptz',
      fieldName: 'push_dispatched_at',
      nullable: true,
    },
    pushLeaseToken: {
      type: 'uuid',
      fieldName: 'push_lease_token',
      nullable: true,
    },
    pushLeaseUntil: {
      type: 'timestamptz',
      fieldName: 'push_lease_until',
      nullable: true,
    },
  },
});
