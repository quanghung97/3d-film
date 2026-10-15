import { Global, Module } from '@nestjs/common';
import { JyotishClient } from 'public-vedic-sdk';
import { GlobalConfigModule } from '../../config/global-config.module';
import { IdentityModule } from '../identity/identity.module';
import type { AppConfig } from '../../config/app.config';
import {
  VedicGrpcClient,
  JYOTISH_CLIENT,
} from './services/vedic-grpc-client.service';
import { VedicRestClient } from './services/vedic-rest-client.service';
import { VedicController } from './controllers/vedic.controller';
import { VedicDashaController } from './controllers/vedic-dasha.controller';
import { VedicBasicInfoController } from './controllers/vedic-basic-info.controller';
import { VedicNumerologyController } from './controllers/vedic-numerology.controller';

/**
 * @Global — 5 of 6 Wave-1 feature modules (all but `journal`) inject
 * VedicGrpcClient/VedicRestClient, and `vedic` depends on nothing else in
 * this repo, so there's zero cycle risk (same justification as
 * SecurityModule/QuotaModule already being @Global). See
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-brainstorm.md
 * §Foundation: modules/vedic/.
 */
@Global()
@Module({
  imports: [GlobalConfigModule, IdentityModule],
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
  ],
  exports: [VedicGrpcClient, VedicRestClient],
  controllers: [
    VedicController,
    VedicDashaController,
    VedicBasicInfoController,
    VedicNumerologyController,
  ],
})
export class VedicModule {}
