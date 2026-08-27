import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { AppException } from '@common/exceptions';
import { Plan } from '../entities/plan.entity';
import type { PlanDto } from '../dto';
import type { PaymentProvider } from '../enums';

// #52: same TTL-cache shape as EntitlementService's PREMIUM_CACHE_TTL_MS, but
// much longer — the plan catalog is an admin-managed table that changes far
// less often than per-user subscription/entitlement state, so a 5-minute
// staleness window is an acceptable tradeoff against re-querying on every
// call (previously cached forever, with no way to ever pick up a catalog
// change without a process restart).
const PLAN_CACHE_TTL_MS = 5 * 60 * 1000;

@Injectable()
export class PlanService {
  private plans: PlanDto[] | null = null;
  private plansExpiresAt = 0;

  constructor(private readonly em: EntityManager) {}

  async findAll(): Promise<PlanDto[]> {
    if (this.plans && Date.now() < this.plansExpiresAt) return this.plans;
    const plans = await this.em.find(
      Plan,
      {},
      { orderBy: { sortOrder: 'ASC' } },
    );
    this.plans = plans.map((plan) => this.toPlanDto(plan));
    this.plansExpiresAt = Date.now() + PLAN_CACHE_TTL_MS;
    return this.plans;
  }

  async mapProductToPlan(
    provider: PaymentProvider,
    productRef: string,
  ): Promise<PlanDto> {
    const plan = await this.findPlanForProduct(provider, productRef);
    if (!plan) {
      throw new AppException('PAY-005', 404);
    }
    return plan;
  }

  /**
   * HIGH-26: non-throwing lookup used by PaymentController to resolve the
   * `isLifetime` signal before calling an adapter. Returns `null` instead of
   * throwing PAY-005 so an uncatalogued productRef doesn't newly reject a
   * verify/checkout call that previously reached the adapter unchecked —
   * that validation still happens where it always did (mapProductToPlan,
   * inside SubscriptionService.verifyAndActivate for the verify path).
   */
  async findPlanForProduct(
    provider: PaymentProvider,
    productRef: string,
  ): Promise<PlanDto | null> {
    const plans = await this.findAll();
    for (const plan of plans) {
      const refs = plan.productRefs?.[provider];
      if (refs?.includes(productRef)) {
        return plan;
      }
    }
    return null;
  }

  private toPlanDto(plan: Plan): PlanDto {
    return {
      id: plan.id,
      name: plan.name,
      slug: plan.slug,
      priceMonthly: plan.priceMonthly,
      priceYearly: plan.priceYearly,
      features: plan.features,
      sortOrder: plan.sortOrder,
      productRefs: plan.productRefs,
    };
  }
}
