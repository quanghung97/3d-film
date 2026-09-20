import { EntitySchema } from '@mikro-orm/core';
import { QuotaSubject } from './quota-subject.entity';

/**
 * QUOTA_IDENTITY_ALIAS — `HMAC(provider + ':' + providerSubject)` -> quota
 * subject. Every linked provider maps to one subject; the alias row is
 * repointed on merge, never duplicated (see `QuotaIdentityService`, Task 3).
 *
 * Standalone (does not extend BaseEntity) — an internal aggregate of
 * `quota_subjects` with no user linkage and no soft-delete/audit need. FK to
 * `quota_subjects` is `on delete cascade` — the pair is an internal
 * aggregate, and the sweep deletes the subject as the root (database
 * reference, "FK policy for the new tables").
 */
export class QuotaIdentityAlias {
  id!: string;
  aliasHash!: Buffer;
  quotaSubjectId!: QuotaSubject | string;
  createdAt!: Date;
  reassignedAt?: Date | null;
}

export const quotaIdentityAliasSchema = new EntitySchema<QuotaIdentityAlias>({
  class: QuotaIdentityAlias,
  tableName: 'quota_identity_aliases',
  uniques: [
    {
      name: 'quota_identity_aliases_alias_hash_unique',
      properties: ['aliasHash'],
    },
  ],
  indexes: [
    {
      name: 'quota_identity_aliases_quota_subject_id_index',
      properties: ['quotaSubjectId'],
    },
  ],
  properties: {
    id: { type: 'uuid', primary: true, defaultRaw: 'gen_random_uuid()' },
    aliasHash: { type: 'Buffer', fieldName: 'alias_hash' },
    quotaSubjectId: {
      kind: 'm:1',
      entity: () => QuotaSubject,
      mapToPk: true,
      joinColumn: 'quota_subject_id',
      deleteRule: 'cascade',
      foreignKeyName: 'quota_identity_aliases_quota_subject_id_foreign',
    },
    createdAt: {
      type: 'Date',
      fieldName: 'created_at',
      defaultRaw: 'now()',
      onCreate: () => new Date(),
    },
    reassignedAt: {
      type: 'Date',
      fieldName: 'reassigned_at',
      nullable: true,
    },
  },
});
