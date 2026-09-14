import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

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
  // HIGH-26: null = never expires (Lifetime one-time purchase).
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
}
