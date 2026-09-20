import { Controller, Headers, HttpCode, Post, Req } from '@nestjs/common';
import { SkipThrottle } from '@nestjs/throttler';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { SkipApiEnvelope } from '@common/decorators';
import { AppException } from '@common/exceptions';

import { PaymentProvider, StorePaymentProvider } from '../enums';
import { PaymentGatewayRegistry } from '../adapters/payment-gateway.registry';
import type { RawWebhook } from '../adapters/payment-gateway.adapter';
import type {
  NormalizedWebhookEvent,
  VerifiedStoreSubscription,
} from '../interfaces';
import { StoreClaimService } from '../services/store-claim.service';

@ApiTags('Payments Webhooks')
@Controller('payments/webhooks')
export class PaymentWebhookController {
  constructor(
    @InjectPinoLogger(PaymentWebhookController.name)
    private readonly logger: PinoLogger,
    private readonly registry: PaymentGatewayRegistry,
    private readonly storeClaimService: StoreClaimService,
  ) {}

  @Post('apple')
  @SkipApiEnvelope()
  @HttpCode(200)
  @ApiOperation({
    summary: 'Receive an authenticated Apple Store notification',
  })
  @ApiResponse({ status: 200, description: 'Webhook processed or ignored' })
  @ApiResponse({ status: 400, description: 'PAY-001 malformed Store payload' })
  @ApiResponse({
    status: 401,
    description: 'PAY-001 failed Apple authentication',
  })
  @ApiResponse({ status: 503, description: 'PAY-001 retryable Store failure' })
  handleAppleWebhook(
    @Req() req: Request,
    @Headers() headers: Record<string, string | string[] | undefined>,
  ) {
    return this.handleStoreWebhook(StorePaymentProvider.APPLE, req, headers);
  }

  @Post('google')
  @SkipApiEnvelope()
  @HttpCode(200)
  @ApiOperation({
    summary: 'Receive an authenticated Google RTDN notification',
  })
  @ApiResponse({ status: 200, description: 'Webhook processed or ignored' })
  @ApiResponse({ status: 400, description: 'PAY-001 malformed Store payload' })
  @ApiResponse({
    status: 401,
    description: 'PAY-001 failed Google authentication',
  })
  @ApiResponse({ status: 503, description: 'PAY-001 retryable Store failure' })
  handleGoogleWebhook(
    @Req() req: Request,
    @Headers() headers: Record<string, string | string[] | undefined>,
  ) {
    return this.handleStoreWebhook(StorePaymentProvider.GOOGLE, req, headers);
  }

  @Post('stripe')
  @SkipApiEnvelope()
  @HttpCode(200)
  @SkipThrottle()
  @ApiOperation({ summary: 'Legacy Stripe webhook is unavailable' })
  @ApiResponse({ status: 400, description: 'PAY-001' })
  async handleStripeWebhook(): Promise<never> {
    throw new AppException('PAY-001', 400);
  }

  private async handleStoreWebhook(
    provider: StorePaymentProvider,
    req: Request,
    headers: Record<string, string | string[] | undefined>,
  ) {
    const adapter = this.registry.resolveStore(provider);
    const event = await this.parseWebhook(
      adapter.parseWebhook.bind(adapter),
      provider,
      this.rawWebhook(req, headers),
    );

    // Prefer the snapshot the adapter already built straight from the
    // provider's own webhook payload (e.g. Apple's signed transaction +
    // renewal info) over a live refetch, when the adapter offers one.
    const verifiedSnapshot = event.verifiedSnapshot;
    const refetch = verifiedSnapshot
      ? async (): Promise<VerifiedStoreSubscription | null> => verifiedSnapshot
      : adapter.refetchStoreSubscription
        ? () => adapter.refetchStoreSubscription!(event.providerSubscriptionId)
        : null;
    if (!refetch) {
      throw new AppException('PAY-001', 503);
    }

    const result = await this.storeClaimService.processStoreWebhook(
      provider,
      event,
      refetch,
    );
    return { status: result.status };
  }

  private rawWebhook(
    req: Request,
    headers: Record<string, string | string[] | undefined>,
  ): RawWebhook {
    const rawBody = (req as Request & { rawBody?: Buffer }).rawBody;
    return {
      body: rawBody ?? (req.body as string | Buffer),
      headers,
    };
  }

  private async parseWebhook(
    parse: (raw: RawWebhook) => Promise<NormalizedWebhookEvent>,
    provider: PaymentProvider | StorePaymentProvider,
    raw: RawWebhook,
  ): Promise<NormalizedWebhookEvent> {
    try {
      return await parse(raw);
    } catch (error) {
      if (error instanceof AppException) throw error;
      this.logger.warn(
        `Webhook parse failed for ${provider}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
      throw new AppException('PAY-001', 400);
    }
  }
}
