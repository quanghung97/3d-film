import { Module, type ClassProvider } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';
import { SecurityModule } from '@common/security/security.module';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';

import { GlobalConfigModule } from '@/config/global-config.module';
import { subscriptionSchema } from './entities/subscription.entity';
import { planSchema } from './entities/plan.entity';
import { webhookEventSchema } from './entities/webhook-event.entity';
import { subscriptionOwnershipLogSchema } from './entities/subscription-ownership-log.entity';
import {
  PAYMENT_GATEWAY_ADAPTER,
  type PaymentGatewayAdapter,
} from './adapters/payment-gateway.adapter';
import { PaymentGatewayRegistry } from './adapters/payment-gateway.registry';
import { AppleAdapter } from './adapters/apple/apple.adapter';
import { GoogleAdapter } from './adapters/google/google.adapter';
import { StripeAdapter } from './adapters/stripe/stripe.adapter';
import { PlanService } from './services/plan.service';
import { SubscriptionService } from './services/subscription.service';
import { EntitlementService } from './services/entitlement.service';
import { PaymentController } from './controllers/payment.controller';
import { PaymentWebhookController } from './controllers/payment-webhook.controller';
import { SubscriptionExpiryTask } from './tasks/subscription-expiry.task';
import { WebhookEventCleanupTask } from './tasks/webhook-event-cleanup.task';

const services = [PlanService, SubscriptionService, EntitlementService];
const tasks = [SubscriptionExpiryTask, WebhookEventCleanupTask];

// NestJS supports `multi` at runtime but omits it from ClassProvider's type, so
// extend it locally rather than erasing types with `as any` — provide/useClass
// stay checked.
type MultiClassProvider = ClassProvider<PaymentGatewayAdapter> & {
  multi: true;
};

// Multi-provider: every adapter is registered under the shared
// PAYMENT_GATEWAY_ADAPTER token so the registry receives them as an array.
const adapterProviders: MultiClassProvider[] = [
  { provide: PAYMENT_GATEWAY_ADAPTER, useClass: AppleAdapter, multi: true },
  { provide: PAYMENT_GATEWAY_ADAPTER, useClass: GoogleAdapter, multi: true },
  { provide: PAYMENT_GATEWAY_ADAPTER, useClass: StripeAdapter, multi: true },
];

@Module({
  imports: [
    MikroOrmModule.forFeature([
      subscriptionSchema,
      planSchema,
      webhookEventSchema,
      subscriptionOwnershipLogSchema,
    ]),
    SecurityModule,
    // Adapters + EntitlementService inject APP_CONFIG (not @Global).
    GlobalConfigModule,
  ],
  controllers: [PaymentController, PaymentWebhookController],
  providers: [
    ...services,
    ...tasks,
    PaymentGatewayRegistry,
    {
      provide: ENTITLEMENT_READER,
      useClass: EntitlementService,
    },
    ...adapterProviders,
  ],
  exports: [...services, PaymentGatewayRegistry, ENTITLEMENT_READER],
})
export class PaymentModule {}
