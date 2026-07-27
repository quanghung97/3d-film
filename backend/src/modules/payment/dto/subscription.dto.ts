export class SubscriptionDto {
  id!: string;
  userId!: string;
  planId!: string;
  provider!: string;
  providerSubscriptionId!: string;
  status!: string;
  currentPeriodStart!: Date;
  currentPeriodEnd!: Date;
  autoRenewing!: boolean;
  productRef?: string;
}
