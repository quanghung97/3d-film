// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { VedicController } from '@/modules/vedic/controllers/vedic.controller';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';

const USER_ID = '11111111-1111-1111-1111-111111111111';

describe('VedicController — personalized calendar / muhurta', () => {
  let controller: VedicController;
  const vedic = {
    listPersonas: jest.fn(),
    checkCusp: jest.fn(),
    personalizedCalendar: jest.fn(),
    muhurta: jest.fn(),
  };
  const identity = {
    getOrHeal: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [VedicController],
      providers: [
        { provide: VedicGrpcClient, useValue: vedic },
        { provide: CustomerChartResolverService, useValue: identity },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({ canActivate: () => true })
      .compile();
    controller = moduleRef.get(VedicController);
  });

  describe('POST vedic/personalized-calendar', () => {
    it('resolves customerId from the user then delegates to the grpc client', async () => {
      identity.getOrHeal.mockResolvedValue({
        customerId: 'cust-1',
        chartId: 'ch-1',
      });
      const result = { days: [{ date: '2026-08-01' }] };
      vedic.personalizedCalendar.mockResolvedValue(result);

      const dto = { from: '2026-08-01', to: '2026-08-31' };
      const out = await controller.personalizedCalendar(USER_ID, dto);

      expect(identity.getOrHeal).toHaveBeenCalledWith(USER_ID);
      expect(vedic.personalizedCalendar).toHaveBeenCalledWith({
        customerId: 'cust-1',
        chartId: 'ch-1',
        from: '2026-08-01',
        to: '2026-08-31',
        mode: 'vedic',
        language: 'vi',
        currentTimezone: undefined,
      });
      expect(out).toBe(result);
    });
  });

  describe('POST vedic/muhurta', () => {
    it('resolves customerId then delegates with the current location', async () => {
      identity.getOrHeal.mockResolvedValue({
        customerId: 'cust-2',
        chartId: 'ch-2',
      });
      const result = {
        available: true,
        windows: [],
        sunriseTime: '05:30',
        sunsetTime: '18:45',
      };
      vedic.muhurta.mockResolvedValue(result);

      const dto = {
        date: '2026-08-15',
        purpose: 'marriage',
        currentLatitude: 21.0285,
        currentLongitude: 105.8542,
      };
      const out = await controller.muhurta(USER_ID, dto);

      expect(identity.getOrHeal).toHaveBeenCalledWith(USER_ID);
      expect(vedic.muhurta).toHaveBeenCalledWith({
        customerId: 'cust-2',
        chartId: 'ch-2',
        date: '2026-08-15',
        purpose: 'marriage',
        mode: 'vedic',
        language: 'vi',
        currentTimezone: undefined,
        currentLatitude: 21.0285,
        currentLongitude: 105.8542,
      });
      expect(out).toBe(result);
    });
  });
});
