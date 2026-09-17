import { ApiProperty } from '@nestjs/swagger';

import {
  STORE_PRODUCT_IDS,
  type StoreBillingPeriod,
  type StoreProductId,
} from '../constants';
import { StorePaymentProvider } from '../enums';

export class PaymentEntitlementDto {
  @ApiProperty({ enum: ['free', 'pro'] })
  plan!: 'free' | 'pro';
}

export class PaymentSubscriptionSnapshotDto {
  @ApiProperty({ enum: StorePaymentProvider })
  provider!: StorePaymentProvider;

  @ApiProperty({ enum: STORE_PRODUCT_IDS })
  currentProductId!: StoreProductId;

  @ApiProperty({ enum: ['monthly', 'yearly'] })
  billingPeriod!: StoreBillingPeriod;

  @ApiProperty({
    enum: [
      'active',
      'grace_period',
      'billing_retry',
      'expired',
      'revoked',
      'superseded',
    ],
  })
  status!: string;

  @ApiProperty({ format: 'date-time' })
  currentPeriodStart!: string;

  @ApiProperty({ format: 'date-time' })
  currentPeriodEnd!: string;

  @ApiProperty()
  autoRenewing!: boolean;

  @ApiProperty({ enum: STORE_PRODUCT_IDS, nullable: true })
  pendingProductId!: StoreProductId | null;

  @ApiProperty({ type: String, format: 'date-time', nullable: true })
  pendingEffectiveAt!: string | null;
}

export class ConversationQuotaDto {
  @ApiProperty({
    description:
      'Conversation slots left in the current day, in the caller tier. Display only — the send endpoint remains authoritative.',
  })
  remaining!: number;

  @ApiProperty({ description: "The caller tier's daily conversation limit." })
  limit!: number;
}

export class PaymentStateSnapshotDto {
  @ApiProperty({ type: () => PaymentEntitlementDto })
  entitlement!: PaymentEntitlementDto;

  @ApiProperty({ type: () => PaymentSubscriptionSnapshotDto, nullable: true })
  subscription!: PaymentSubscriptionSnapshotDto | null;

  @ApiProperty({ type: () => ConversationQuotaDto })
  conversationQuota!: ConversationQuotaDto;
}
