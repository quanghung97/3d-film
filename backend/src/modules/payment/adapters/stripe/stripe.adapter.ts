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

    // HIGH-26: a Lifetime purchase is a one-time Stripe payment, not a
    // recurring subscription — `mode: 'payment'` instead of the hardcoded
    // 'subscription'. `isLifetime` is resolved by the controller from the
    // Plan catalog. `subscription_data` is subscription-mode-only (Stripe
    // rejects it under mode: 'payment'), so it's only attached when not
    // Lifetime; the userId still reaches Stripe via top-level `metadata`.
    const session = await this.getStripe().checkout.sessions.create({
      mode: input.isLifetime ? 'payment' : 'subscription',
      line_items: [
        {
          price: input.productRef,
          quantity: 1,
        },
      ],
      success_url: input.successUrl ?? 'https://example.com/success',
      cancel_url: input.cancelUrl ?? 'https://example.com/cancel',
      metadata: input.metadata,
      // Propagate the user id onto the subscription so webhooks can be tied
      // back to a user without a prior subscription row.
      ...(input.userId && !input.isLifetime
        ? { subscription_data: { metadata: { userId: input.userId } } }
        : {}),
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

    const eventType = this.mapStripeEvent(event);
    const {
      providerSubscriptionId,
      userId,
      productRef,
      currentPeriodStart,
      currentPeriodEnd,
      endedAt,
    } = this.extractEventMeta(event);

    return {
      provider: PaymentProvider.STRIPE,
      eventId: event.id,
      eventType,
      providerSubscriptionId,
      userId,
      productRef,
      currentPeriodStart,
      currentPeriodEnd,
      endedAt,
      occurredAt: new Date(event.created * 1000),
      refund:
        eventType === 'refunded'
          ? { reason: 'refund', at: new Date(event.created * 1000) }
          : undefined,
    };
  }

  /**
   * Recover the provider subscription id, the owning user id, and the product
   * (price) ref from a Stripe event. The user id is carried on the
   * subscription's metadata (set in createCheckout); fall back to the
   * customer-subscription object when the event is an invoice.
   */
  private extractEventMeta(event: Stripe.Event): {
    providerSubscriptionId: string;
    userId?: string;
    productRef?: string;
    currentPeriodStart?: Date;
    currentPeriodEnd?: Date;
    endedAt?: Date;
  } {
    const obj = event.data.object as Record<string, any>;

    if (event.type.startsWith('invoice.')) {
      const subscriptionId =
        typeof obj.subscription === 'string' ? obj.subscription : '';
      const userId =
        obj.metadata?.userId ??
        (obj.subscription && typeof obj.subscription === 'object'
          ? obj.subscription.metadata?.userId
          : undefined);
      return {
        providerSubscriptionId: subscriptionId,
        userId,
      };
    }

    if (event.type.startsWith('customer.subscription.')) {
      // Carry the actual period so createFromWebhook doesn't always fall back
      // to 30 days on first subscription creation. The field shape differs by
      // Stripe API version (nested `current_period` vs `current_period_start`),
      // so read defensively off the already-`any` payload.
      const periodStart = obj.current_period?.start ?? obj.current_period_start;
      const periodEnd = obj.current_period?.end ?? obj.current_period_end;
      // SEC Vuln4: Stripe only sets ended_at once the subscription has actually
      // ended (customer.subscription.deleted). A cancel_at_period_end update
      // leaves it null, so this naturally stays undefined there — preserving
      // the graceful-cancel vs immediate-revoke distinction that
      // subscription.service.ts's `canceled` branch relies on.
      const endedAt = obj.ended_at;
      return {
        providerSubscriptionId: obj.id ?? '',
        userId: obj.metadata?.userId,
        productRef: obj.items?.data?.[0]?.price?.id,
        currentPeriodStart:
          typeof periodStart === 'number'
            ? new Date(periodStart * 1000)
            : undefined,
        currentPeriodEnd:
          typeof periodEnd === 'number'
            ? new Date(periodEnd * 1000)
            : undefined,
        endedAt:
          typeof endedAt === 'number' ? new Date(endedAt * 1000) : undefined,
      };
    }

    if (event.type.startsWith('charge.')) {
      // A charge.refunded/refund.updated event only carries the charge id
      // (ch_…), not the subscription id the local row is keyed by. Recover the
      // subscription id (charge.invoice.subscription) and the user id
      // (subscription/charge metadata) so applyWebhookEvent can find the
      // subscription and mark it refunded. Without this, lookup-by-charge-id
      // fails, userId stays undefined, and PAY-009 (503) loops forever while the
      // user keeps premium.
      // `obj` is already `any` (the installed @types/stripe Charge has no
      // `invoice` field), so read it off the payload directly.
      const invoiceRef = obj.invoice;
      const invoice =
        typeof invoiceRef === 'string' ? { id: invoiceRef } : invoiceRef;
      const subRef = (invoice as Record<string, any>)?.subscription;
      const subscription = typeof subRef === 'string' ? { id: subRef } : subRef;
      const providerSubscriptionId = subscription?.id ?? '';
      const userId =
        (subscription as Record<string, any>)?.metadata?.userId ??
        obj.metadata?.userId;
      return { providerSubscriptionId, userId };
    }

    return { providerSubscriptionId: obj.id ?? '' };
  }

  private mapStripeEvent(
    event: Stripe.Event,
  ): NormalizedWebhookEvent['eventType'] {
    // The event OBJECT (not just its type string) is needed to distinguish
    // intent: a portal cancellation sets cancel_at_period_end, and a real
    // renewal is marked by the invoice's billing_reason.
    const object = event.data.object as any;
    switch (event.type) {
      case 'customer.subscription.created':
        return 'purchased';
      case 'customer.subscription.updated':
        // Stripe fires `updated` for EVERY subscription change — including the
        // user turning OFF auto-renew in the portal. If they did, signal the
        // cancellation. Otherwise stay neutral: a non-cancel update is either
        // noise (metadata/price edits) or a redundant echo of the renewal that
        // the `invoice.payment_succeeded` (subscription_cycle) event covers.
        // Mapping it blindly to `renewed` would force autoRenewing=true and
        // silently UN-CANCEL a portal cancellation.
        return object?.cancel_at_period_end === true ? 'canceled' : 'unknown';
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
        // A trial-about-to-end WARNING, not a payment. Mapping to `purchased`
        // would create a brand-new ACTIVE subscription for a still-trialing user
        // and silently grant premium if the `created` webhook was missed/deduped.
        return 'unknown';
      case 'invoice.payment_succeeded':
        // Only the periodic cycle charge is a renewal. A one-off/manual payment
        // or a setup invoice must not grant premium or reset the period.
        return object?.billing_reason === 'subscription_cycle'
          ? 'renewed'
          : 'unknown';
      case 'invoice.payment_failed':
        return 'grace_period';
      default:
        // Any unmapped Stripe event is a no-op: it must never extend or grant
        // premium. Mirrors the Apple/Google adapters' default of 'unknown'.
        return 'unknown';
    }
  }
}
