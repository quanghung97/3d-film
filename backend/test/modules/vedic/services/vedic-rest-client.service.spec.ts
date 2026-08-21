// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import {
  VedicRestClient,
  VedicRestError,
} from '@/modules/vedic/services/vedic-rest-client.service';

const APP_CONFIG = {
  vedic: {
    grpcHost: 'localhost',
    grpcPort: 50051,
    grpcUseTls: false,
    partnerApiKey: 'sk_test_key',
    restBaseUrl: 'http://localhost:3000/api/v1',
  },
};

describe('VedicRestClient', () => {
  let service: VedicRestClient;

  beforeEach(async () => {
    global.fetch = jest.fn();
    const moduleRef = await Test.createTestingModule({
      providers: [
        VedicRestClient,
        { provide: 'APP_CONFIG', useValue: APP_CONFIG },
      ],
    }).compile();
    service = moduleRef.get(VedicRestClient);
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('findOrCreateCustomer() POSTs /partner/customers with Bearer <PARTNER_API_KEY>', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'cust-1' }),
    });

    const id = await service.findOrCreateCustomer({
      name: 'Alice',
      gender: 'female',
    });

    expect(id).toBe('cust-1');
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/customers',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
          'Content-Type': 'application/json',
        }),
      }),
    );
  });

  it('createChart() POSTs /partner/charts with Bearer <PARTNER_API_KEY>', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'chart-1', result: { ascSign: 'Leo' } }),
    });

    const result = await service.createChart({
      customerId: 'cust-1',
      date: '2000-01-01',
      time: '10:00:00',
      place: 'Hanoi',
      latitude: 21.0278,
      longitude: 105.8342,
      gender: 'female',
    });

    expect(result).toEqual({ id: 'chart-1', result: { ascSign: 'Leo' } });
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/charts',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
          'Content-Type': 'application/json',
        }),
      }),
    );
  });

  it('createCompatibility() POSTs /partner/compatibility with Bearer <PARTNER_API_KEY>', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      json: async () => ({ id: 'compat-1', result: { score: 80 } }),
    });

    const result = await service.createCompatibility({
      customerId: 'cust-1',
      partnerA: { chartId: 'chart-a' },
      partnerB: { chartId: 'chart-b' },
    });

    expect(result).toEqual({
      compatibilityId: 'compat-1',
      result: { score: 80 },
    });
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/compatibility',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
          'Content-Type': 'application/json',
        }),
      }),
    );
  });

  it('customerExists() GETs /partner/customers/:id and returns true on 200', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: true,
      status: 200,
    });

    const exists = await service.customerExists('cust-1');

    expect(exists).toBe(true);
    expect(global.fetch).toHaveBeenCalledWith(
      'http://localhost:3000/api/v1/partner/customers/cust-1',
      expect.objectContaining({
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_test_key',
        }),
      }),
    );
  });

  it('customerExists() returns false on 404 (not a thrown error)', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: false,
      status: 404,
      text: async () => 'Not Found',
    });

    const exists = await service.customerExists('cust-missing');

    expect(exists).toBe(false);
  });

  it('throws when the partner API returns a non-2xx response', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: false,
      status: 400,
      text: async () => 'gender must be one of the following values',
    });

    await expect(
      service.findOrCreateCustomer({ name: 'Bob', gender: 'male' }),
    ).rejects.toThrow('400');
  });

  it('throws a VedicRestError carrying the parsed status/code/message from the JSON error envelope', async () => {
    (global.fetch as jest.Mock).mockResolvedValue({
      ok: false,
      status: 429,
      text: async () =>
        JSON.stringify({
          error: 'Rate limit exceeded',
          code: 'QUOTA-001',
        }),
    });

    let caught: VedicRestError | undefined;
    try {
      await service.findOrCreateCustomer({ name: 'Bob', gender: 'male' });
    } catch (err) {
      caught = err as VedicRestError;
    }

    expect(caught).toBeInstanceOf(VedicRestError);
    expect(caught?.status).toBe(429);
    expect(caught?.code).toBe('QUOTA-001');
    expect(caught?.message).toBe('Rate limit exceeded');
  });
});
