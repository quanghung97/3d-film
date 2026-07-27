import { IsString, IsNotEmpty, IsOptional, IsEnum } from 'class-validator';
import { PaymentProvider } from '../enums';

export class CreateCheckoutDto {
  @IsEnum(PaymentProvider)
  provider!: PaymentProvider;

  @IsString()
  @IsNotEmpty()
  productRef!: string;

  @IsString()
  @IsOptional()
  successUrl?: string;

  @IsString()
  @IsOptional()
  cancelUrl?: string;
}
