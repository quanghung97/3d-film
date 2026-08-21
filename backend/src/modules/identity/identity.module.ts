import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { birthDataSchema } from './entities/birth-data.entity';
import { CustomerChartResolverService } from './services/customer-chart-resolver.service';

/**
 * Foundation leaf module — owns `BirthData` and resolves/caches the caller's
 * core-vedic customer/chart ids. `identity` has no outgoing dependency on
 * `onboarding`/`rectification`; both future modules import `IdentityModule`
 * directly (this direction only), so there is zero cycle risk. See
 * docs/specs/planning/vedic-partner-architecture/2026-08-21-brainstorm.md
 * §Foundation: modules/identity/.
 *
 * `VedicRestClient` is available for injection without an `imports:` edge
 * here since `VedicModule` is `@Global()`.
 */
@Module({
  imports: [MikroOrmModule.forFeature([birthDataSchema])],
  providers: [CustomerChartResolverService],
  exports: [CustomerChartResolverService],
})
export class IdentityModule {}
