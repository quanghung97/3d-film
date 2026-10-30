import {
  IsEnum,
  IsIn,
  IsNotEmpty,
  IsOptional,
  IsString,
  ValidateIf,
} from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { STORE_PRODUCT_IDS } from '../constants';
import { StorePaymentProvider } from '../enums';

export class StoreClaimDto {
  @ApiProperty({ enum: StorePaymentProvider })
  @IsEnum(StorePaymentProvider)
  provider!: StorePaymentProvider;

  @ApiPropertyOptional({
    enum: STORE_PRODUCT_IDS,
    description:
      'Required for Apple; optional for Google (verified from the base plan)',
  })
  @ValidateIf(
    (dto: StoreClaimDto) =>
      dto.provider === StorePaymentProvider.APPLE ||
      dto.productRef !== undefined,
  )
  @IsIn(STORE_PRODUCT_IDS)
  productRef?: (typeof STORE_PRODUCT_IDS)[number];

  @ApiProperty({ description: 'Opaque terminal Store verification proof' })
  @IsString()
  @IsNotEmpty()
  receiptData!: string;

  @ApiPropertyOptional({
    description: 'Optional legacy Store correlation identifier',
  })
  @IsString()
  @IsOptional()
  orderId?: string;
}
