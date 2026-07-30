import { Injectable, Inject } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { ConfigService } from '@nestjs/config';
import { PaymentProvider } from '../../enums';
import type {
  PaymentGatewayAdapter,
  CreateCheckoutInput,
  CheckoutSession,
  RawWebhook,
} from '../payment-gateway.adapter';
import type { NormalizedWebhookEvent } from '../../interfaces';
import { AppException } from '@common/exceptions';
import Stripe from 'stripe';

/**
 * Stripe adapter.
 *
 * Uses the Stripe SDK to create Checkout Sessions and parse webhooks.
 * Reads STRIPE_SECRET_KEY / STRIPE_WEBHOOK_SECRET from ConfigService.
 * Fails at first use, not at construction — app boots without Stripe env.
 */
@Injectable()
export class StripeAdapter implements PaymentGatewayAdapter {
  readonly provider = PaymentProvider.STRIPE;
  private stripe: Stripe | null = null;

  constructor(
    @InjectPinoLogger(StripeAdapter.name) private readonly logger: PinoLogger,
    @Inject(ConfigService) private readonly config: ConfigService,
  ) {}

  private getStripe(): Stripe {
    if (this.stripe) return this.stripe;
    const secretKey = this.config.get<string>('STRIPE_SECRET_KEY');
    if (!secretKey) {
      throw new AppException('PAY-007', 502);
    }
    this.stripe = new Stripe(secretKey, { apiVersion: '2026-06-24.dahlia' });
    return this.stripe;
  }

  private getWebhookSecret(): string {
    return this.config.get<string>('STRIPE_WEBHOOK_SECRET') ?? '';
  }

  async createCheckout(input: CreateCheckoutInput): Promise<CheckoutSession> {
    if (!input.productRef) {
      throw new AppException('PAY-005', 404);
    }

    const session = await this.getStripe().checkout.sessions.create({
      mode: 'subscription',
      line_items: [
        {
          price: input.productRef,
          quantity: 1,
        },
      ],
      success_url: input.successUrl ?? 'https://example.com/success',
      cancel_url: input.cancelUrl ?? 'https://example.com/cancel',
      metadata: input.metadata,
    });

    return {
      url: session.url ?? undefined,
      clientSecret: session.client_secret ?? undefined,
      sessionId: session.id,
    };
  }

  async parseWebhook(raw: RawWebhook): Promise<NormalizedWebhookEvent> {
    const signature = (raw.headers['stripe-signature'] ?? raw.signature) as
      | string
      | undefined;

    if (!signature) {
      throw new AppException('PAY-008', 400);
    }

    const webhookSecret = this.getWebhookSecret();
    if (!webhookSecret) {
      this.logger.warn('Stripe webhook secret not configured');
      throw new AppException('PAY-008', 400);
    }

    let event: Stripe.Event;
    try {
      event = this.getStripe().webhooks.constructEvent(
        typeof raw.body === 'string' ? raw.body : raw.body.toString('utf-8'),
        signature,
        webhookSecret,
      );
    } catch (err) {
      this.logger.warn(
        `Stripe webhook signature verification failed: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
      throw new AppException('PAY-008', 400);
    }

    const subscription = event.data.object as
      | Stripe.Subscription
      | Stripe.Charge;
    const providerSubscriptionId = 'id' in subscription ? subscription.id : '';

    const eventType = this.mapStripeEvent(event.type);

    return {
      provider: PaymentProvider.STRIPE,
      eventId: event.id,
      eventType,
      providerSubscriptionId,
      occurredAt: new Date(event.created * 1000),
      refund:
        eventType === 'refunded'
          ? { reason: 'refund', at: new Date(event.created * 1000) }
          : undefined,
    };
  }

  private mapStripeEvent(
    eventType: string,
  ): NormalizedWebhookEvent['eventType'] {
    switch (eventType) {
      case 'customer.subscription.created':
        return 'purchased';
      case 'customer.subscription.updated':
        return 'renewed';
      case 'customer.subscription.deleted':
        return 'canceled';
      case 'charge.refunded':
      case 'charge.refund.updated':
        return 'refunded';
      case 'customer.subscription.pending_update_applied':
        return 'price_changed';
      case 'customer.subscription.pending_update_expired':
        return 'expired';
      case 'customer.subscription.trial_will_end':
        return 'purchased';
      case 'invoice.payment_succeeded':
        return 'renewed';
      case 'invoice.payment_failed':
        return 'grace_period';
      default:
        return 'renewed';
    }
  }
}
