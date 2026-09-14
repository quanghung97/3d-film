import { Injectable, Inject } from '@nestjs/common';
import { PaymentProvider, StorePaymentProvider } from '../enums';
import { AppException } from '@common/exceptions';
import {
  PAYMENT_GATEWAY_ADAPTER,
  type PaymentGatewayAdapter,
} from './payment-gateway.adapter';

@Injectable()
export class PaymentGatewayRegistry {
  private readonly map = new Map<PaymentProvider, PaymentGatewayAdapter>();

  constructor(
    @Inject(PAYMENT_GATEWAY_ADAPTER)
    adapters: PaymentGatewayAdapter[],
  ) {
    const list = Array.isArray(adapters) ? adapters : [adapters];
    for (const adapter of list) {
      if (adapter) {
        this.map.set(adapter.provider, adapter);
      }
    }
  }

  /**
   * Resolve a payment gateway adapter by provider.
   * Throws PAY-001 if the provider is unsupported or the flow is not available.
   */
  resolve(provider: PaymentProvider): PaymentGatewayAdapter {
    const adapter = this.map.get(provider);
    if (!adapter) {
      throw new AppException('PAY-001', 400);
    }
    return adapter;
  }

  /** Resolve only Store-backed adapters; Stripe is never a claim provider. */
  resolveStore(provider: StorePaymentProvider | string): PaymentGatewayAdapter {
    if (
      provider !== StorePaymentProvider.APPLE &&
      provider !== StorePaymentProvider.GOOGLE
    ) {
      throw new AppException('PAY-001', 400);
    }

    return this.resolve(provider as unknown as PaymentProvider);
  }
}
