// @ts-nocheck
import { jest } from '@jest/globals';
import { Global, Module } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { EntityManager as CoreEntityManager } from '@mikro-orm/core';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { VedicPeriodCacheService } from '@/modules/vedic/services/vedic-period-cache.service';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import {
  VedicGrpcClient,
  JYOTISH_CLIENT,
} from '@/modules/vedic/services/vedic-grpc-client.service';
import { NotificationPeriodCacheService } from '@/modules/notifications/services/notification-period-cache.service';
import { EventNotificationPlannerService } from '@/modules/notifications/services/event-notification-planner.service';

// ConfigModule validates at import time, before its testing override is used.
const originalQuotaSecret = process.env.QUOTA_ALIAS_HMAC_SECRET;
process.env.QUOTA_ALIAS_HMAC_SECRET ??= 'b'.repeat(64);
const { GlobalConfigModule } = await import('@/config/global-config.module');
const { I18nModule } = await import('@/i18n/i18n.module');
const { NotificationPlanningModule } =
  await import('@/modules/notifications/notification-planning.module');
const { NotificationsModule } =
  await import('@/modules/notifications/notifications.module');

@Module({})
class EmptyModule {}

const em = { getRepository: jest.fn(() => ({})) };
@Global()
@Module({
  providers: [
    { provide: EntityManager, useValue: em },
    { provide: CoreEntityManager, useValue: em },
  ],
  exports: [EntityManager, CoreEntityManager],
})
class DatabaseModule {}

@Module({
  imports: [NotificationPlanningModule],
  providers: [
    {
      provide: 'SCHEDULER_CACHE',
      useFactory: (cache) => cache,
      inject: [NotificationPeriodCacheService],
    },
  ],
})
class SchedulerConsumerModule {}

describe('NotificationPlanningModule shared period provider', () => {
  afterAll(() => {
    if (originalQuotaSecret === undefined)
      delete process.env.QUOTA_ALIAS_HMAC_SECRET;
    else process.env.QUOTA_ALIAS_HMAC_SECRET = originalQuotaSecret;
  });
  it('resolves the notification alias and downstream scheduler to the same Vedic instance', async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [DatabaseModule, SchedulerConsumerModule],
    })
      .overrideModule(GlobalConfigModule)
      .useModule(EmptyModule)
      .overrideModule(I18nModule)
      .useModule(EmptyModule)
      .overrideModule(NotificationsModule)
      .useModule(EmptyModule)
      .overrideProvider(VedicRestClient)
      .useValue({ computePratyantardasha: jest.fn() })
      .overrideProvider(VedicGrpcClient)
      .useValue({})
      .overrideProvider(JYOTISH_CLIENT)
      .useValue({})
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .useMocker(() => ({}))
      .compile();
    expect(NotificationPeriodCacheService).toBe(VedicPeriodCacheService);
    const shared = moduleRef.get(VedicPeriodCacheService);
    expect(moduleRef.get('SCHEDULER_CACHE')).toBe(shared);
    expect(moduleRef.get(EventNotificationPlannerService).periods).toBe(shared);
    await moduleRef.close();
  });
});
