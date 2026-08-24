import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { DevicePlatform } from '../enums';

export class DeviceToken extends BaseEntity {
  userId!: string;
  token!: string;
  platform!: DevicePlatform;
  lastUsedAt?: Date;
}

export const deviceTokenSchema = new EntitySchema<DeviceToken, BaseEntity>({
  class: DeviceToken,
  extends: baseEntitySchema,
  tableName: 'device_tokens',
  // DB migration created a single-column unique on `token` (+ index on userId);
  // keep the entity in sync so findOne({ token }) / nativeDelete({ token: { $in } })
  // stay index-backed and the schema matches what's deployed.
  uniques: [{ properties: ['token'] }],
  indexes: [{ properties: ['userId'] }],
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id' },
    token: { type: 'text' },
    platform: { type: 'string' },
    lastUsedAt: { type: 'Date', fieldName: 'last_used_at', nullable: true },
  },
});
