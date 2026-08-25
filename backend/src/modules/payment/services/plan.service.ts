import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { AppException } from '@common/exceptions';
import { Plan } from '../entities/plan.entity';
import type { PlanDto } from '../dto';
import type { PaymentProvider } from '../enums';

@Injectable()
export class PlanService {
  private plans: PlanDto[] | null = null;

  constructor(private readonly em: EntityManager) {}

  async findAll(): Promise<PlanDto[]> {
    if (this.plans) return this.plans;
    const plans = await this.em.find(
      Plan,
      {},
      { orderBy: { sortOrder: 'ASC' } },
    );
    this.plans = plans.map((plan) => this.toPlanDto(plan));
    return this.plans;
  }

  async mapProductToPlan(
    provider: PaymentProvider,
    productRef: string,
  ): Promise<PlanDto> {
    const plans = await this.findAll();
    for (const plan of plans) {
      const refs = plan.productRefs?.[provider];
      if (refs?.includes(productRef)) {
        return plan;
      }
    }
    throw new AppException('PAY-005', 404);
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
