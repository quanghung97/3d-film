import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { User } from '@/modules/users/entities/user.entity';
import type { UpcomingTransitsResponseDto } from '../dto';

export class HomeUpcomingTransitCache extends BaseEntity {
  userId!: User | string;
  cacheKey!: string;
  response!: UpcomingTransitsResponseDto;
  fetchedAt!: Date;
  expiresAt!: Date;
}

export const homeUpcomingTransitCacheSchema = new EntitySchema<
  HomeUpcomingTransitCache,
  BaseEntity
>({
  class: HomeUpcomingTransitCache,
  extends: baseEntitySchema,
  tableName: 'home_upcoming_transit_caches',
  uniques: [
    {
      properties: ['cacheKey'],
      name: 'home_upcoming_transit_caches_cache_key_unique',
    },
  ],
  indexes: [
    {
      properties: ['userId'],
      name: 'home_upcoming_transit_caches_user_id_index',
    },
    {
      properties: ['expiresAt'],
      name: 'home_upcoming_transit_caches_expires_at_index',
    },
  ],
  properties: {
    userId: {
      kind: 'm:1',
      entity: () => User,
      mapToPk: true,
      joinColumn: 'user_id',
      deleteRule: 'cascade',
      foreignKeyName: 'home_upcoming_transit_caches_user_id_foreign',
    },
    cacheKey: { type: 'text', fieldName: 'cache_key' },
    response: { type: 'jsonb' },
    fetchedAt: { type: 'timestamptz', fieldName: 'fetched_at' },
    expiresAt: { type: 'timestamptz', fieldName: 'expires_at' },
  },
});
