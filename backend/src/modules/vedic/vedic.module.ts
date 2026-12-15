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
import { VedicChartFilmController } from './controllers/vedic-chart-film.controller';
import { VedicChartFilmClient } from './services/vedic-chart-film-client.service';
import { VedicRestClient } from './services/vedic-rest-client.service';
import { VedicDashaService } from './services/vedic-dasha.service';
import { VedicPeriodCacheService } from './services/vedic-period-cache.service';
import { CalendarMonthCacheService } from './services/calendar-month-cache.service';
import { calendarMonthCacheSchema } from './entities/calendar-month-cache.entity';
import { birthDataSchema } from '../identity/entities/birth-data.entity';
import { notificationPeriodCacheSchema } from '../notifications/entities/notification-period-cache.entity';
import { userSchema } from '../users/entities/user.entity';
import { VedicController } from './controllers/vedic.controller';
import { VedicDashaController } from './controllers/vedic-dasha.controller';
import { VedicBasicInfoController } from './controllers/vedic-basic-info.controller';
import { VedicBasicInfoService } from './services/vedic-basic-info.service';
import { VedicNumerologyController } from './controllers/vedic-numerology.controller';
import { VedicSkyEphemerisController } from './controllers/vedic-sky-ephemeris.controller';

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
    MikroOrmModule.forFeature([
      notificationPeriodCacheSchema,
      userSchema,
      birthDataSchema,
      calendarMonthCacheSchema,
    ]),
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
    VedicChartFilmClient,
    VedicRestClient,
    VedicBasicInfoService,
    VedicDashaService,
    VedicPeriodCacheService,
    CalendarMonthCacheService,
  ],
  exports: [
    VedicChartFilmClient,
    VedicGrpcClient,
    VedicRestClient,
    VedicPeriodCacheService,
    CalendarMonthCacheService,
  ],
  controllers: [
    VedicController,
    VedicChartFilmController,
    VedicDashaController,
    VedicBasicInfoController,
    VedicNumerologyController,
    VedicSkyEphemerisController,
  ],
})
export class VedicModule {}
