import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';

/**
 * USER — account created/loaded via social OAuth (docs/design/database/user.md).
 *
 * The uuid PK is `BaseEntity.id` (mapped to the `user_id` column below). Concrete
 * feature columns are snake_case in the DB via `fieldName`. Soft-delete travels
 * on the inherited `deletedAt` + global `softDelete` filter from baseEntitySchema.
 */
export class User extends BaseEntity {
  email?: string | null;
  authProvider!: string;
  providerUserId!: string;
  language!: string;
  timezone!: string;
}

export const userSchema = new EntitySchema<User, BaseEntity>({
  class: User,
  extends: baseEntitySchema,
  tableName: 'users',
  indexes: [{ properties: ['email'] }],
  uniques: [{ properties: ['authProvider', 'providerUserId'] }],
  properties: {
    email: { type: 'string', nullable: true },
    authProvider: { type: 'string', fieldName: 'auth_provider' },
    providerUserId: { type: 'string', fieldName: 'provider_user_id' },
    language: { type: 'string' },
    timezone: { type: 'string', default: 'UTC' },
  },
});
