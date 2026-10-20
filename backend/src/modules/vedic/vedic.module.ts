import { Global, Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { JyotishClient } from 'public-vedic-sdk';
import { GlobalConfigModule } from '../../config/global-config.module';
import { IdentityModule } from '../identity/identity.module';
import type { AppConfig } from '../../config/app.config';
import {
  VedicGrpcClient,
  JYOTISH_CLIENT,
} from './services/vedic-grpc-client.service';
import { VedicRestClient } from './services/vedic-rest-client.service';
import { VedicDashaService } from './services/vedic-dasha.service';
import { VedicPeriodCacheService } from './services/vedic-period-cache.service';
import { notificationPeriodCacheSchema } from '../notifications/entities/notification-period-cache.entity';
import { userSchema } from '../users/entities/user.entity';
import { VedicController } from './controllers/vedic.controller';
import { VedicDashaController } from './controllers/vedic-dasha.controller';
import { VedicBasicInfoController } from './controllers/vedic-basic-info.controller';
import { VedicBasicInfoService } from './services/vedic-basic-info.service';
import { VedicNumerologyController } from './controllers/vedic-numerology.controller';

/**
 * @Global — feature modules share the Core clients and period cache. Identity
 * owns the natal snapshot, while Vedic owns the cached period calculation;
 * notification planning imports this module for the same provider. See
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-brainstorm.md
 * §Foundation: modules/vedic/.
 */
@Global()
@Module({
  imports: [
    GlobalConfigModule,
    IdentityModule,
    MikroOrmModule.forFeature([notificationPeriodCacheSchema, userSchema]),
  ],
  providers: [
    {
      provide: JYOTISH_CLIENT,
      useFactory: (config: AppConfig): JyotishClient =>
        new JyotishClient(config.vedic.partnerApiKey, {
          host: config.vedic.grpcHost,
          port: config.vedic.grpcPort,
          useTls: config.vedic.grpcUseTls,
        }),
      inject: ['APP_CONFIG'],
    },
    VedicGrpcClient,
    VedicRestClient,
    VedicBasicInfoService,
    VedicDashaService,
    VedicPeriodCacheService,
  ],
  exports: [VedicGrpcClient, VedicRestClient, VedicPeriodCacheService],
  controllers: [
    VedicController,
    VedicDashaController,
    VedicBasicInfoController,
    VedicNumerologyController,
  ],
})
export class VedicModule {}
