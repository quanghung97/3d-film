import { IsString, IsNotEmpty, IsOptional, IsEnum } from 'class-validator';
import { PaymentProvider } from '../enums';

export class VerifyPurchaseDto {
  @IsEnum(PaymentProvider)
  provider!: PaymentProvider;

  @IsString()
  @IsNotEmpty()
  productRef!: string;

  @IsString()
  @IsNotEmpty()
  receiptData!: string;

  @IsString()
  @IsOptional()
  orderId?: string;
}
