import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { AppException } from '@common/exceptions';
import { Plan } from '../entities/plan.entity';
import type { PaymentProvider } from '../enums';

@Injectable()
export class PlanService {
  private plans: Plan[] | null = null;

  constructor(private readonly em: EntityManager) {}

  async findAll(): Promise<Plan[]> {
    if (this.plans) return this.plans;
    this.plans = await this.em.find(
      Plan,
      {},
      { orderBy: { sortOrder: 'ASC' } },
    );
    return this.plans;
  }

  async mapProductToPlan(
    provider: PaymentProvider,
    productRef: string,
  ): Promise<Plan> {
    const plans = await this.findAll();
    for (const plan of plans) {
      const refs = plan.productRefs?.[provider];
      if (refs?.includes(productRef)) {
        return plan;
      }
    }
    throw new AppException('PAY-005', 404);
  }
}
