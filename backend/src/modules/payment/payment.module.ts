import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { SecurityModule } from '@common/security/security.module';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';

import { subscriptionSchema } from './entities/subscription.entity';
import { planSchema } from './entities/plan.entity';
import { webhookEventSchema } from './entities/webhook-event.entity';
import { subscriptionOwnershipLogSchema } from './entities/subscription-ownership-log.entity';
import { subscriptionLineageSchema } from './entities/subscription-lineage.entity';
import { subscriptionGoogleTokenAliasSchema } from './entities/subscription-google-token-alias.entity';
import { subscriptionOwnershipEventSchema } from './entities/subscription-ownership-event.entity';
import { subscriptionTransactionEventSchema } from './entities/subscription-transaction-event.entity';
import { PAYMENT_GATEWAY_ADAPTER } from './adapters/payment-gateway.adapter';
import { PaymentGatewayRegistry } from './adapters/payment-gateway.registry';
import { AppleAdapter } from './adapters/apple/apple.adapter';
import { GoogleAdapter } from './adapters/google/google.adapter';
import { StripeAdapter } from './adapters/stripe/stripe.adapter';
import { PlanService } from './services/plan.service';
import { SubscriptionService } from './services/subscription.service';
import { EntitlementService } from './services/entitlement.service';
import { EntitlementTicketService } from './services/entitlement-ticket.service';
import { StoreClaimService } from './services/store-claim.service';
import { PaymentStateService } from './services/payment-state.service';
import { PaymentController } from './controllers/payment.controller';
import { PaymentWebhookController } from './controllers/payment-webhook.controller';
import { EntitlementController } from './controllers/entitlement.controller';
const services = [
  PlanService,
  SubscriptionService,
  EntitlementService,
  EntitlementTicketService,
  PaymentStateService,
  StoreClaimService,
];

// NestJS's ClassProvider has no real `multi` support (three providers under the
// same token silently collapse to the last one registered — confirmed at
// runtime). Register each adapter under its own class token, then combine them
// into the PAYMENT_GATEWAY_ADAPTER array via a factory provider so
// PaymentGatewayRegistry still receives all three.
const adapterClasses = [AppleAdapter, GoogleAdapter, StripeAdapter];

@Module({
  imports: [
    MikroOrmModule.forFeature([
      subscriptionSchema,
      planSchema,
      webhookEventSchema,
      subscriptionOwnershipLogSchema,
      subscriptionLineageSchema,
      subscriptionGoogleTokenAliasSchema,
      subscriptionOwnershipEventSchema,
      subscriptionTransactionEventSchema,
    ]),
    SecurityModule,
  ],
  controllers: [
    PaymentController,
    PaymentWebhookController,
    EntitlementController,
  ],
  providers: [
    ...services,
    ...adapterClasses,
    PaymentGatewayRegistry,
    {
      provide: ENTITLEMENT_READER,
      useExisting: EntitlementService,
    },
    {
      provide: PAYMENT_GATEWAY_ADAPTER,
      useFactory: (
        apple: AppleAdapter,
        google: GoogleAdapter,
        stripe: StripeAdapter,
      ) => [apple, google, stripe],
      inject: [AppleAdapter, GoogleAdapter, StripeAdapter],
    },
  ],
  exports: [...services, PaymentGatewayRegistry, ENTITLEMENT_READER],
})
export class PaymentModule {}
