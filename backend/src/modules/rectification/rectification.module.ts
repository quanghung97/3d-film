import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { IdentityModule } from '@/modules/identity/identity.module';
import { LifeMapModule } from '@/modules/life-map/life-map.module';
import { PaymentEntitlementModule } from '@/modules/payment/payment-entitlement.module';

import { rectificationSessionSchema } from './entities/rectification-session.entity';
import { rectificationEventSchema } from './entities/rectification-event.entity';
import { lifeEventSchema } from './entities/life-event.entity';
import { RectificationController } from './controllers/rectification.controller';
import { RectificationService } from './services/rectification.service';

/**
 * F03 rectification module. `IdentityModule` is imported for
 * `CustomerChartResolverService` (apply/swap re-create the chart) — same
 * one-way, zero-cycle relationship `onboarding.module.ts` relies on.
 * `VedicModule`/`QuotaModule` are `@Global()` so no explicit import is needed
 * to inject `VedicGrpcClient`/`QuotaService`.
 *
 * `PaymentEntitlementModule` supplies `ENTITLEMENT_READER` for
 * `getRecommended`'s tier read. It is imported explicitly because that token
 * is not global (`SecurityModule` declares it but does not provide it), and
 * it is the narrower of the two providers — `QuotaModule` itself imports it,
 * and it pulls in nothing but `MikroOrmModule.forFeature`, so no cycle.
 */
@Module({
  imports: [
    // autoLoadEntities is on, so forFeature registers these concrete schemas.
    // userSchema/birthDataSchema are owned by users/identity respectively but
    // RectificationService reads them directly via EntityManager — same
    // re-registration pattern as onboarding.module.ts.
    MikroOrmModule.forFeature([
      rectificationSessionSchema,
      rectificationEventSchema,
      lifeEventSchema,
      userSchema,
      birthDataSchema,
    ]),
    IdentityModule,
    LifeMapModule,
    SecurityModule,
    PaymentEntitlementModule,
  ],
  controllers: [RectificationController],
  providers: [RectificationService],
  exports: [RectificationService],
})
export class RectificationModule {}
