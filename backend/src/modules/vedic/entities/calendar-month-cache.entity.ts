import { EntitySchema } from '@mikro-orm/core';
import type { PersonalizedCalendarResponse } from 'public-vedic-sdk';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { User } from '@/modules/users/entities/user.entity';
import type { CalendarMonthRequest } from '../interfaces';

export class CalendarMonthCache extends BaseEntity {
  userId!: User | string;
  cacheKey!: string;
  request!: CalendarMonthRequest;
  result?: PersonalizedCalendarResponse | null;
  nextAttemptAt?: Date | null;
  lastAttemptAt?: Date | null;
  refreshLeaseToken?: string | null;
  refreshLeaseUntil?: Date | null;
  attempts: number = 0;
  priority: number = 0;
  expiresAt!: Date;
}

export const calendarMonthCacheSchema = new EntitySchema<
  CalendarMonthCache,
  BaseEntity
>({
  class: CalendarMonthCache,
  extends: baseEntitySchema,
  tableName: 'calendar_month_caches',
  uniques: [
    {
      properties: ['cacheKey'],
      name: 'calendar_month_caches_cache_key_unique',
    },
  ],
  indexes: [
    { properties: ['userId'], name: 'calendar_month_caches_user_id_index' },
    {
      properties: ['priority', 'nextAttemptAt', 'id'],
      name: 'calendar_month_caches_priority_next_attempt_at_id_index',
      where: '"next_attempt_at" is not null',
    },
    {
      properties: ['lastAttemptAt'],
      name: 'calendar_month_caches_last_attempt_at_index',
    },
    {
      properties: ['refreshLeaseUntil'],
      name: 'calendar_month_caches_refresh_lease_until_index',
      where: '"refresh_lease_until" is not null',
    },
    {
      properties: ['expiresAt'],
      name: 'calendar_month_caches_expires_at_index',
    },
  ],
  properties: {
    userId: {
      kind: 'm:1',
      entity: () => User,
      mapToPk: true,
      joinColumn: 'user_id',
      deleteRule: 'cascade',
      foreignKeyName: 'calendar_month_caches_user_id_foreign',
    },
    cacheKey: { type: 'text', fieldName: 'cache_key' },
    request: { type: 'jsonb' },
    result: { type: 'jsonb', nullable: true },
    nextAttemptAt: {
      type: 'timestamptz',
      fieldName: 'next_attempt_at',
      nullable: true,
    },
    lastAttemptAt: {
      type: 'timestamptz',
      fieldName: 'last_attempt_at',
      nullable: true,
    },
    refreshLeaseToken: {
      type: 'uuid',
      fieldName: 'refresh_lease_token',
      nullable: true,
    },
    refreshLeaseUntil: {
      type: 'timestamptz',
      fieldName: 'refresh_lease_until',
      nullable: true,
    },
    attempts: { type: 'integer', default: 0 },
    priority: { type: 'integer', default: 0 },
    expiresAt: { type: 'timestamptz', fieldName: 'expires_at' },
  },
});
