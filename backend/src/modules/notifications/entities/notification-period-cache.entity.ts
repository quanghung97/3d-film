import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import type { Language } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import type { PratyantardashaResult } from '@/modules/vedic/interfaces/pratyantardasha.interface';

export class NotificationPeriodCache extends BaseEntity {
  userId?: User | string;
  language?: Language;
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
      properties: ['userId'],
      name: 'notification_period_caches_user_id_index',
    },
    {
      properties: ['expiresAt'],
      name: 'notification_period_caches_expires_at_index',
    },
  ],
  properties: {
    userId: {
      kind: 'm:1',
      entity: () => User,
      mapToPk: true,
      joinColumn: 'user_id',
      nullable: true,
      deleteRule: 'cascade',
      foreignKeyName: 'notification_period_caches_user_id_foreign',
    },
    cacheKey: { type: 'text', fieldName: 'cache_key' },
    language: { type: 'text', nullable: true },
    result: { type: 'jsonb' },
    expiresAt: { type: 'timestamptz', fieldName: 'expires_at' },
  },
});
