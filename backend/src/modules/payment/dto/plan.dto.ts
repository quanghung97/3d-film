export class PlanDto {
  id!: string;
  name!: string;
  slug!: string;
  priceMonthly!: number;
  priceYearly!: number;
  features!: Record<string, unknown>;
  sortOrder!: number;
  productRefs?: Record<string, string[]>;
}
