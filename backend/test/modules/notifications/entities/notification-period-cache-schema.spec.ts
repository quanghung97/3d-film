// @ts-nocheck
import { notificationPeriodCacheSchema } from '@/modules/notifications/entities/notification-period-cache.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';

describe('Period cache ownership schema', () => {
  it('keeps shared rows nullable while cascading owned rows on account deletion', () => {
    expect(notificationPeriodCacheSchema.meta.properties.userId).toMatchObject({
      kind: 'm:1',
      mapToPk: true,
      joinColumn: 'user_id',
      nullable: true,
      deleteRule: 'cascade',
      foreignKeyName: 'notification_period_caches_user_id_foreign',
    });
    expect(notificationPeriodCacheSchema.meta.indexes).toContainEqual({
      properties: ['userId'],
      name: 'notification_period_caches_user_id_index',
    });
  });

  it('labels period meaning snapshots with a nullable account language', () => {
    expect(
      notificationPeriodCacheSchema.meta.properties.language,
    ).toMatchObject({
      type: 'text',
      nullable: true,
    });
    expect(birthDataSchema.meta.properties.chartResultLanguage).toMatchObject({
      type: 'text',
      fieldName: 'chart_result_language',
      nullable: true,
    });
  });
});
