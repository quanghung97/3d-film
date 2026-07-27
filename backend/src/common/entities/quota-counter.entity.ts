import { EntitySchema } from '@mikro-orm/core';

export class QuotaCounter {
  key!: string;
  count: number = 0;
}

export const quotaCounterSchema = new EntitySchema<QuotaCounter>({
  class: QuotaCounter,
  tableName: 'quota_counters',
  properties: {
    key: { type: 'string', primary: true },
    count: { type: 'integer', default: 0 },
  },
});
