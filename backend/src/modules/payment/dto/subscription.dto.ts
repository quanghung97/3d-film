export class SubscriptionDto {
  id!: string;
  userId!: string;
  planId!: string;
  provider!: string;
  providerSubscriptionId!: string;
  status!: string;
  currentPeriodStart!: Date;
  // HIGH-26: null = never expires (Lifetime one-time purchase).
  currentPeriodEnd!: Date | null;
  autoRenewing!: boolean;
  productRef?: string;
}
