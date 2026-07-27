// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { AppException } from '@common/exceptions';
import { PaymentProvider } from '@/modules/payment/enums';
import { PAYMENT_GATEWAY_ADAPTER } from '@/modules/payment/adapters/payment-gateway.adapter';
import { PaymentGatewayRegistry } from '@/modules/payment/adapters/payment-gateway.registry';
import type { PaymentGatewayAdapter } from '@/modules/payment/adapters/payment-gateway.adapter';

describe('PaymentGatewayRegistry', () => {
  it('returns the registered adapter for a known provider', () => {
    const appleAdapter = {
      provider: PaymentProvider.APPLE,
      verifyPurchase: jest.fn(),
      parseWebhook: jest.fn(),
    } as unknown as PaymentGatewayAdapter;

    const registry = new PaymentGatewayRegistry([appleAdapter]);

    const result = registry.resolve(PaymentProvider.APPLE);
    expect(result).toBe(appleAdapter);
  });

  it('throws PAY-001 for an unknown provider', () => {
    const registry = new PaymentGatewayRegistry([]);

    expect(() => registry.resolve('unknown' as PaymentProvider)).toThrow(
      AppException,
    );
    try {
      registry.resolve('unknown' as PaymentProvider);
    } catch (e: unknown) {
      expect(e).toBeInstanceOf(AppException);
      expect((e as AppException).code ?? (e as AppException).message).toBe(
        'PAY-001',
      );
    }
  });

  it('resolves from DI injected adapters', async () => {
    const appleAdapter = {
      provider: PaymentProvider.APPLE,
      verifyPurchase: jest.fn(),
      parseWebhook: jest.fn(),
    } as unknown as PaymentGatewayAdapter;

    const moduleRef = await Test.createTestingModule({
      providers: [
        PaymentGatewayRegistry,
        {
          provide: PAYMENT_GATEWAY_ADAPTER,
          useValue: appleAdapter,
          multi: true,
        },
      ],
    }).compile();

    const registry = moduleRef.get(PaymentGatewayRegistry);
    expect(registry.resolve(PaymentProvider.APPLE)).toBe(appleAdapter);
  });
});
