import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { User } from '@/modules/users/entities/user.entity';
import type { UpcomingTransitCardDto } from '@/modules/home/dto';

export class NotificationUpcomingCache extends BaseEntity {
  userId!: User | string;
  cacheKey!: string;
  cards!: UpcomingTransitCardDto[];
  expiresAt!: Date;
}

export const notificationUpcomingCacheSchema = new EntitySchema<
  NotificationUpcomingCache,
  BaseEntity
>({
  class: NotificationUpcomingCache,
  extends: baseEntitySchema,
  tableName: 'notification_upcoming_caches',
  uniques: [
    {
      properties: ['cacheKey'],
      name: 'notification_upcoming_caches_cache_key_unique',
    },
  ],
  indexes: [
    {
      properties: ['userId'],
      name: 'notification_upcoming_caches_user_id_index',
    },
    {
      properties: ['expiresAt'],
      name: 'notification_upcoming_caches_expires_at_index',
    },
  ],
  properties: {
    userId: {
      kind: 'm:1',
      entity: () => User,
      mapToPk: true,
      joinColumn: 'user_id',
      deleteRule: 'cascade',
      foreignKeyName: 'notification_upcoming_caches_user_id_foreign',
    },
    cacheKey: { type: 'text', fieldName: 'cache_key' },
    cards: { type: 'jsonb' },
    expiresAt: { type: 'timestamptz', fieldName: 'expires_at' },
  },
});
