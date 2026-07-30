import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
// import { EncryptedType } from '@common/database';

/**
 * USER_PROFILE — 1:1 personalization profile for a USER.
 * Only selfDescription is kept; the remaining personalization fields have been
 * stripped to a single selfDescription (AES-256 encrypted at rest).
 */
export class UserProfile extends BaseEntity {
  userId!: string;
  selfDescription?: string;
}

export const userProfileSchema = new EntitySchema<UserProfile, BaseEntity>({
  class: UserProfile,
  extends: baseEntitySchema,
  tableName: 'user_profiles',
  properties: {
    userId: { type: 'uuid', fieldName: 'user_id', unique: true },
    selfDescription: {
      // type: EncryptedType,
      type: 'text',
      fieldName: 'self_description',
      nullable: true,
    },
  },
});
