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

import { PaymentGatewayRegistry } from '../adapters/payment-gateway.registry';
import { PlanService } from '../services/plan.service';
import { SubscriptionService } from '../services/subscription.service';
import { EntitlementService } from '../services/entitlement.service';
import { VerifyPurchaseDto } from '../dto/verify-purchase.dto';
import { CreateCheckoutDto } from '../dto/create-checkout.dto';
import {
  PaymentStateSnapshotDto,
  StoreClaimResultDto,
} from '../dto';
import type { StoreClaimDto } from '../dto';
import { PlanDto } from '../dto/plan.dto';
import type { SubscriptionDto } from '../dto/subscription.dto';
import {
  isStoreProductId,
  PAYMENT_CONSTANTS,
  LIFETIME_PLAN_SLUG,
} from '../constants';
import { StorePaymentProvider } from '../enums';
import { StoreClaimService } from '../services/store-claim.service';
import { PaymentStateService } from '../services/payment-state.service';
import type {
  VerifyPurchaseInput,
  CreateCheckoutInput,
} from '../adapters/payment-gateway.adapter';

@ApiTags('Payments')
@Controller('payments')
@UseGuards(JwtAuthGuard)
@ApiBearerAuth()
export class PaymentController {
  constructor(
    private readonly registry: PaymentGatewayRegistry,
    private readonly planService: PlanService,
    private readonly subscriptionService: SubscriptionService,
    private readonly entitlement: EntitlementService,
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
  @ApiOperation({ summary: 'Create a Stripe checkout session' })
  async checkout(
    @CurrentUserId() userId: string,
    @Body() dto: CreateCheckoutDto,
  ): Promise<{ url?: string; clientSecret?: string; sessionId?: string }> {
    const adapter = this.registry.resolve(dto.provider);
    if (!adapter.createCheckout) {
      throw new AppException('PAY-001', 400);
    }

    // HIGH-26: same non-throwing resolution as verify() — picks 'payment'
    // vs 'subscription' checkout mode without newly rejecting an
    // uncatalogued productRef that previously reached Stripe unchecked.
    const plan = await this.planService.findPlanForProduct(
      dto.provider,
      dto.productRef,
    );
    const input: CreateCheckoutInput = {
      productRef: dto.productRef,
      successUrl: dto.successUrl,
      cancelUrl: dto.cancelUrl,
      metadata: { userId },
      isLifetime: plan?.slug === LIFETIME_PLAN_SLUG,
    };

    return adapter.createCheckout(input);
  }

  @Get('subscription')
  @ApiOperation({ summary: 'Get current user subscription' })
  async getSubscription(
    @CurrentUserId() userId: string,
  ): Promise<SubscriptionDto | null> {
    return this.subscriptionService.getActiveSubscription(userId);
  }

  @Get('plans')
  @ApiOperation({ summary: 'List all plans' })
  async getPlans(): Promise<PlanDto[]> {
    return this.planService.findAll();
  }

  private assertStoreClaimInput(dto: StoreClaimDto): void {
    if (
      (dto.provider !== StorePaymentProvider.APPLE &&
        dto.provider !== StorePaymentProvider.GOOGLE) ||
      !isStoreProductId(dto.productRef)
    ) {
      throw new AppException('PAY-001', 400);
    }
  }
}
