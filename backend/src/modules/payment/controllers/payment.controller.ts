import { Controller, Get, Post, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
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
import { PlanDto } from '../dto/plan.dto';
import type { SubscriptionDto } from '../dto/subscription.dto';
import { PAYMENT_CONSTANTS, LIFETIME_PLAN_SLUG } from '../constants';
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
  async verify(
    @CurrentUserId() userId: string,
    @Body() dto: VerifyPurchaseDto,
  ): Promise<SubscriptionDto> {
    const adapter = this.registry.resolve(dto.provider);
    if (!adapter.verifyPurchase) {
      throw new AppException('PAY-001', 400);
    }

    // HIGH-26: resolve isLifetime up front (cheap — PlanService caches the
    // catalog) so the adapter knows which verification API to call for a
    // one-time purchase. Non-throwing: an uncatalogued productRef still
    // reaches the adapter as before and fails PAY-005 later inside
    // SubscriptionService.verifyAndActivate, same as pre-fix behavior.
    const plan = await this.planService.findPlanForProduct(
      dto.provider,
      dto.productRef,
    );
    const input: VerifyPurchaseInput = {
      receiptData: dto.receiptData,
      productRef: dto.productRef,
      orderId: dto.orderId,
      isLifetime: plan?.slug === LIFETIME_PLAN_SLUG,
    };

    const normalized = await adapter.verifyPurchase(input);

    const result = await this.subscriptionService.verifyAndActivate(
      userId,
      normalized,
      dto.productRef,
    );

    await this.entitlement.invalidate(userId);
    return result;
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
}
