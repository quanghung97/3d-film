import { ApiProperty } from '@nestjs/swagger';

import {
  STORE_PRODUCT_IDS,
  type StoreBillingPeriod,
  type StoreProductId,
} from '../constants';
import { StorePaymentProvider } from '../enums';

export class PaymentEntitlementDto {
  @ApiProperty({
    enum: ['free', 'pro'],
    description:
      'Authorization-bearing tier. Mobile fails closed to free for an additive unknown value and never grants Pro.',
  })
  plan!: 'free' | 'pro';
}

export class PaymentSubscriptionSnapshotDto {
  @ApiProperty({
    enum: StorePaymentProvider,
    description: 'Closed Store source; clients reject unknown values.',
  })
  provider!: StorePaymentProvider;

  @ApiProperty({
    enum: STORE_PRODUCT_IDS,
    description: 'Closed paid product id; clients reject unknown values.',
  })
  currentProductId!: StoreProductId;

  @ApiProperty({
    enum: ['monthly', 'yearly'],
    description: 'Closed billing period; clients reject unknown values.',
  })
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
    description:
      'Persisted subscription lifecycle; clients reject unknown values.',
  })
  status!: string;

  @ApiProperty({ format: 'date-time' })
  currentPeriodStart!: string;

  @ApiProperty({ format: 'date-time' })
  currentPeriodEnd!: string;

  @ApiProperty({
    description: 'True only for an active, Store-verified free trial.',
  })
  isTrial!: boolean;

  @ApiProperty({
    type: String,
    format: 'date-time',
    nullable: true,
    description:
      'Verified trial end in UTC; null when the subscription is not in a free trial.',
  })
  trialEndsAt!: string | null;

  @ApiProperty({
    type: String,
    nullable: true,
    description:
      'Opaque stable identity for this verified trial start; null outside a known active trial. Not a Firebase delivery guarantee.',
  })
  trialStartEventId!: string | null;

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
