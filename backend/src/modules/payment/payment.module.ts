import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { SecurityModule } from '@common/security/security.module';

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
import { PlanService } from './services/plan.service';
import { EntitlementService } from './services/entitlement.service';
import { EntitlementTicketService } from './services/entitlement-ticket.service';
import { StoreClaimService } from './services/store-claim.service';
import { PaymentStateService } from './services/payment-state.service';
import { PaymentController } from './controllers/payment.controller';
import { PaymentWebhookController } from './controllers/payment-webhook.controller';
import { EntitlementController } from './controllers/entitlement.controller';
import { PaymentEntitlementModule } from './payment-entitlement.module';
import { SynastryWalletModule } from '@/modules/synastry/synastry-wallet.module';

const services = [
  PlanService,
  EntitlementTicketService,
  PaymentStateService,
  StoreClaimService,
];

// NestJS's ClassProvider has no real `multi` support. Register each Store
// adapter under its own class token, then combine them for PaymentGatewayRegistry.
const adapterClasses = [AppleAdapter, GoogleAdapter];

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
    PaymentEntitlementModule,
    SynastryWalletModule,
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
      provide: PAYMENT_GATEWAY_ADAPTER,
      useFactory: (apple: AppleAdapter, google: GoogleAdapter) => [
        apple,
        google,
      ],
      inject: [AppleAdapter, GoogleAdapter],
    },
  ],
  exports: [...services, PaymentGatewayRegistry, PaymentEntitlementModule],
})
export class PaymentModule {}
