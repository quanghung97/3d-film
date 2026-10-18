import { EntitySchema } from '@mikro-orm/core';

/** Ephemeral ownership only; no chart data or generated text is stored here. */
export class LifeMapGenerationLease {
  key!: string;
  owner!: string;
  leaseUntil!: Date;
}

export const lifeMapGenerationLeaseSchema =
  new EntitySchema<LifeMapGenerationLease>({
    class: LifeMapGenerationLease,
    tableName: 'life_map_generation_leases',
    properties: {
      key: { type: 'string', length: 64, primary: true },
      owner: { type: 'uuid' },
      leaseUntil: {
        type: 'datetime',
        columnType: 'timestamptz',
        fieldName: 'lease_until',
      },
    },
  });
