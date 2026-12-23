import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

import type { VerifiedPurchaseEnvironment } from '../interfaces';
import { PaymentStateSnapshotDto } from './payment-state-snapshot.dto';

export class SubscriptionDto {
  @ApiProperty()
  id!: string;

  @ApiProperty()
  userId!: string;

  @ApiProperty()
  planId!: string;

  @ApiProperty()
  provider!: string;

  @ApiProperty()
  providerSubscriptionId!: string;

  @ApiProperty()
  status!: string;

  @ApiProperty({ format: 'date-time' })
  currentPeriodStart!: Date;
  @ApiProperty({ type: String, format: 'date-time', nullable: true })
  currentPeriodEnd!: Date | null;

  @ApiProperty()
  autoRenewing!: boolean;

  @ApiPropertyOptional()
  productRef?: string;
}

export class StoreClaimResultDto extends SubscriptionDto {
  @ApiProperty({ type: () => PaymentStateSnapshotDto })
  snapshot!: PaymentStateSnapshotDto;

  @ApiPropertyOptional({
    enum: ['production', 'sandbox'],
    nullable: true,
    description:
      'Provider-verified environment of this claim proof; null when unknown or conflicting.',
  })
  verifiedPurchaseEnvironment?: VerifiedPurchaseEnvironment | null;

  @ApiPropertyOptional({
    type: String,
    nullable: true,
    description:
      'Opaque SHA-256 identity of the exact active verified purchase, only when the proof matches the returned subscription. Null suppresses attribution.',
  })
  verifiedPurchaseEventId?: string | null;
}
