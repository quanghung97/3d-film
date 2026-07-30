import {
  Controller,
  Post,
  Param,
  Req,
  Headers,
  HttpCode,
  ParseEnumPipe,
} from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { ApiTags, ApiOperation, ApiResponse } from '@nestjs/swagger';
import type { Request } from 'express';
import { AppException } from '@common/exceptions';

import { PaymentProvider } from '../enums';
import { PaymentGatewayRegistry } from '../adapters/payment-gateway.registry';
import { SubscriptionService } from '../services/subscription.service';
import { EntitlementService } from '../services/entitlement.service';
import type { RawWebhook } from '../adapters/payment-gateway.adapter';

@ApiTags('Payments Webhooks')
@Controller('payments/webhooks')
export class PaymentWebhookController {
  constructor(
    @InjectPinoLogger(PaymentWebhookController.name)
    private readonly logger: PinoLogger,
    private readonly registry: PaymentGatewayRegistry,
    private readonly subscriptionService: SubscriptionService,
    private readonly entitlement: EntitlementService,
  ) {}

  @Post(':provider')
  @HttpCode(200)
  @ApiOperation({ summary: 'Receive a provider webhook' })
  @ApiResponse({ status: 200, description: 'Webhook processed' })
  @ApiResponse({ status: 400, description: 'Invalid payload or signature' })
  async handleWebhook(
    @Param('provider', new ParseEnumPipe(PaymentProvider))
    provider: PaymentProvider,
    @Req() req: Request,
    @Headers() headers: Record<string, string | string[] | undefined>,
  ) {
    const adapter = this.registry.resolve(provider);

    // Use rawBody (Buffer) when available — required for Stripe HMAC signature
    // verification which must run against the exact bytes before any JSON parsing.
    const rawBody = (req as Request & { rawBody?: Buffer }).rawBody;
    const raw: RawWebhook = {
      body: rawBody ?? (req.body as string | Buffer),
      headers,
    };

    let event;
    try {
      event = await adapter.parseWebhook(raw);
    } catch (err) {
      // adapter.parseWebhook already maps known failures to AppException —
      // preserve that code; only wrap genuinely unexpected errors.
      if (err instanceof AppException) throw err;
      this.logger.warn(
        `Webhook parse failed for ${provider}: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
      throw new AppException('PAY-008', 400);
    }

    // Idempotent claim: if already processed, return 200 silently
    const claimed = await this.subscriptionService.claimWebhookEvent(
      provider,
      event.eventId,
    );
    if (!claimed) {
      return { status: 'already_processed' };
    }

    // Apply webhook event
    const subscription =
      await this.subscriptionService.applyWebhookEvent(event);
    if (subscription) {
      await this.entitlement.invalidate(subscription.userId);
    }

    return { status: 'ok' };
  }
}
