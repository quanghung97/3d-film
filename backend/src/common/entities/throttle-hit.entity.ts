import { EntitySchema } from '@mikro-orm/core';

export class ThrottleHit {
  key!: string;
  expiresAt!: Date;
  count: number = 1;
}

export const throttleHitSchema = new EntitySchema<ThrottleHit>({
  class: ThrottleHit,
  tableName: 'throttle_hits',
  properties: {
    key: { type: 'string', primary: true },
    expiresAt: { type: 'Date', fieldName: 'expires_at' },
    count: { type: 'integer', default: 1 },
  },
});
