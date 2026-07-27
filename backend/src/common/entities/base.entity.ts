import { EntitySchema } from '@mikro-orm/core';

/**
 * Shared base for all persisted entities.
 *
 * NOTE ON MIKROORM v7: the installed `@mikro-orm/core@7.1.4` does NOT export the
 * classic decorators (`@Entity`, `@PrimaryKey`, `@Property`, `@Filter`). v7 moved
 * to the class-less `EntitySchema` / `defineEntity` builder API. The field shape
 * lives on this plain abstract class; the ORM mapping (uuid PK, timestamps,
 * nullable audit columns) and the global `softDelete` filter are declared on the
 * accompanying `baseEntitySchema`, which concrete entity schemas extend via the
 * `extends` option.
 */
export abstract class BaseEntity {
  id!: string;
  createdAt: Date = new Date();
  updatedAt: Date = new Date();
  deletedAt?: Date;
  createdBy?: string;
  updatedBy?: string;
}

export const baseEntitySchema = new EntitySchema<BaseEntity>({
  class: BaseEntity,
  abstract: true,
  filters: {
    softDelete: {
      name: 'softDelete',
      cond: { deletedAt: null },
      default: true,
    },
  },
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    createdAt: { type: 'Date', onCreate: () => new Date() },
    updatedAt: {
      type: 'Date',
      onCreate: () => new Date(),
      onUpdate: () => new Date(),
    },
    deletedAt: { type: 'Date', nullable: true },
    createdBy: { type: 'string', nullable: true },
    updatedBy: { type: 'string', nullable: true },
  },
});
