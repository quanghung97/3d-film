import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Post,
  UseGuards,
} from '@nestjs/common';
import {
  ApiTags,
  ApiBearerAuth,
  ApiOperation,
  ApiResponse,
} from '@nestjs/swagger';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { ThrottlerGuard, Throttle } from '@nestjs/throttler';
import { CurrentUserId } from '@common/decorators';
import { AppException } from '@common/exceptions';

import { VerifyPurchaseDto } from '../dto/verify-purchase.dto';
import { PaymentStateSnapshotDto, StoreClaimResultDto } from '../dto';
import type { StoreClaimDto } from '../dto';
import { isStoreProductId, PAYMENT_CONSTANTS } from '../constants';
import { StorePaymentProvider } from '../enums';
import { StoreClaimService } from '../services/store-claim.service';
import { PaymentStateService } from '../services/payment-state.service';

@ApiTags('Payments')
@Controller('payments')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth()
export class PaymentController {
  constructor(
    private readonly storeClaim: StoreClaimService,
    private readonly paymentState: PaymentStateService,
  ) {}

  @Post('verify')
  @Throttle({
    default: {
      limit: PAYMENT_CONSTANTS.VERIFY_RATE_LIMIT_PER_MIN,
      ttl: 60_000,
    },
  })
  @UseGuards(ThrottlerGuard)
  @ApiOperation({ summary: 'Verify an IAP purchase (Apple/Google)' })
  @ApiResponse({
    status: HttpStatus.OK,
    type: StoreClaimResultDto,
    description: 'Verified Store claim and canonical entitlement snapshot',
  })
  @ApiResponse({ status: HttpStatus.BAD_REQUEST, description: 'PAY-001' })
  @ApiResponse({
    status: HttpStatus.CONFLICT,
    description: 'PAY-002 or PAY-003',
  })
  @ApiResponse({
    status: HttpStatus.SERVICE_UNAVAILABLE,
    description: 'PAY-001',
  })
  @HttpCode(HttpStatus.OK)
  async verify(
    @CurrentUserId() userId: string,
    @Body() dto: VerifyPurchaseDto,
  ): Promise<StoreClaimResultDto> {
    this.assertStoreClaimInput(dto);
    return this.storeClaim.claim(userId, dto);
  }

  @Post('restore')
  @Throttle({
    default: {
      limit: PAYMENT_CONSTANTS.VERIFY_RATE_LIMIT_PER_MIN,
      ttl: 60_000,
    },
  })
  @UseGuards(ThrottlerGuard)
  @ApiOperation({ summary: 'Restore a verified Apple or Google purchase' })
  @ApiResponse({
    status: HttpStatus.OK,
    type: StoreClaimResultDto,
    description: 'Verified Store restore and canonical entitlement snapshot',
  })
  @ApiResponse({ status: HttpStatus.BAD_REQUEST, description: 'PAY-001' })
  @ApiResponse({
    status: HttpStatus.CONFLICT,
    description: 'PAY-002 or PAY-003',
  })
  @ApiResponse({
    status: HttpStatus.SERVICE_UNAVAILABLE,
    description: 'PAY-001',
  })
  @HttpCode(HttpStatus.OK)
  async restore(
    @CurrentUserId() userId: string,
    @Body() dto: VerifyPurchaseDto,
  ): Promise<StoreClaimResultDto> {
    this.assertStoreClaimInput(dto);
    return this.storeClaim.claim(userId, dto);
  }

  @Get('entitlement')
  @ApiOperation({ summary: 'Get the canonical Store entitlement state' })
  @ApiResponse({
    status: HttpStatus.OK,
    type: PaymentStateSnapshotDto,
    description: 'Canonical Store entitlement snapshot',
  })
  async getEntitlement(
    @CurrentUserId() userId: string,
  ): Promise<PaymentStateSnapshotDto> {
    return this.paymentState.getSnapshot(userId);
  }

  @Post('checkout')
  @ApiOperation({ summary: 'Legacy Stripe checkout is unavailable' })
  @ApiResponse({ status: HttpStatus.BAD_REQUEST, description: 'PAY-001' })
  async checkout(): Promise<never> {
    throw new AppException('PAY-001', HttpStatus.BAD_REQUEST);
  }

  @Get('subscription')
  @ApiOperation({ summary: 'Get current user subscription' })
  async getSubscription(): Promise<null> {
    return null;
  }

  @Get('plans')
  @ApiOperation({ summary: 'Legacy payment catalog is unavailable' })
  @ApiResponse({ status: HttpStatus.BAD_REQUEST, description: 'PAY-001' })
  async getPlans(): Promise<never> {
    throw new AppException('PAY-001', HttpStatus.BAD_REQUEST);
  }

  private assertStoreClaimInput(dto: StoreClaimDto): void {
    if (
      (dto.provider !== StorePaymentProvider.APPLE &&
        dto.provider !== StorePaymentProvider.GOOGLE) ||
      (dto.provider === StorePaymentProvider.APPLE &&
        !isStoreProductId(dto.productRef)) ||
      (dto.provider === StorePaymentProvider.GOOGLE &&
        dto.productRef !== undefined &&
        !isStoreProductId(dto.productRef))
    ) {
      throw new AppException('PAY-001', 400);
    }
  }
}
