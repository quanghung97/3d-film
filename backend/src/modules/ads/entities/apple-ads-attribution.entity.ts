import { EntitySchema } from '@mikro-orm/core';
import { BaseEntity, baseEntitySchema } from '@common/entities';
import { User } from '@/modules/users/entities/user.entity';

export class AppleAdsAttribution extends BaseEntity {
  installationId!: string;
  userId!: User | string;
  attributed!: boolean;
  campaignId?: string;
  adGroupId?: string;
  keywordId?: string;
}

export const appleAdsAttributionSchema = new EntitySchema<
  AppleAdsAttribution,
  BaseEntity
>({
  class: AppleAdsAttribution,
  extends: baseEntitySchema,
  tableName: 'apple_ads_attributions',
  uniques: [
    {
      name: 'apple_ads_attributions_installation_id_unique',
      properties: ['installationId'],
    },
  ],
  indexes: [
    { name: 'apple_ads_attributions_user_id_index', properties: ['userId'] },
  ],
  properties: {
    installationId: { type: 'uuid', fieldName: 'installation_id' },
    userId: {
      kind: 'm:1',
      entity: () => User,
      mapToPk: true,
      joinColumn: 'user_id',
      deleteRule: 'cascade',
      foreignKeyName: 'apple_ads_attributions_user_id_foreign',
    },
    attributed: { type: 'boolean' },
    campaignId: { type: 'text', fieldName: 'campaign_id', nullable: true },
    adGroupId: { type: 'text', fieldName: 'ad_group_id', nullable: true },
    keywordId: { type: 'text', fieldName: 'keyword_id', nullable: true },
  },
});
