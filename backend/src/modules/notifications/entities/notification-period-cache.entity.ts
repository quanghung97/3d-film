import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import type { PratyantardashaResult } from '@/modules/vedic/interfaces/pratyantardasha.interface';

export class NotificationPeriodCache extends BaseEntity {
  cacheKey!: string;
  result!: PratyantardashaResult;
  expiresAt!: Date;
}

export const notificationPeriodCacheSchema = new EntitySchema<
  NotificationPeriodCache,
  BaseEntity
>({
  class: NotificationPeriodCache,
  extends: baseEntitySchema,
  tableName: 'notification_period_caches',
  uniques: [
    {
      properties: ['cacheKey'],
      name: 'notification_period_caches_cache_key_unique',
    },
  ],
  indexes: [
    {
      properties: ['expiresAt'],
      name: 'notification_period_caches_expires_at_index',
    },
  ],
  properties: {
    cacheKey: { type: 'text', fieldName: 'cache_key' },
    result: { type: 'jsonb' },
    expiresAt: { type: 'timestamptz', fieldName: 'expires_at' },
  },
});
