import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { userSchema } from '@/modules/users/entities/user.entity';
import { AppleAdsAttributionController } from './controllers/apple-ads-attribution.controller';
import { appleAdsAttributionSchema } from './entities/apple-ads-attribution.entity';
import { AppleAdServicesClient } from './services/apple-ad-services-client.service';
import { AppleAdsAttributionService } from './services/apple-ads-attribution.service';

@Module({
  imports: [MikroOrmModule.forFeature([appleAdsAttributionSchema, userSchema])],
  controllers: [AppleAdsAttributionController],
  providers: [AppleAdsAttributionService, AppleAdServicesClient],
})
export class AdsModule {}
