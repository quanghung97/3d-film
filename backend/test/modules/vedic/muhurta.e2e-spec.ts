// @ts-nocheck
import { CalendarMonthCacheService } from '@/modules/vedic/services/calendar-month-cache.service';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import request from 'supertest';

import { configureApp } from '@/app.setup';
import { TransformInterceptor } from '@common/interceptors';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { VedicController } from '@/modules/vedic/controllers/vedic.controller';
import {
  JYOTISH_CLIENT,
  VedicGrpcClient,
} from '@/modules/vedic/services/vedic-grpc-client.service';

const USER_ID = '11111111-1111-1111-1111-111111111111';
const BODY = {
  date: '2026-08-15',
  purpose: 'marriage',
  currentTimezone: 'Asia/Ho_Chi_Minh',
  currentLatitude: 21.0285,
  currentLongitude: 105.8542,
};

describe('POST /api/v1/vedic/muhurta — unfiltered SDK response', () => {
  let app;
  const sdk = { muhurta: jest.fn() };
  const identity = {
    getOrHeal: jest.fn(),
    resolveCurrentLocation: jest.fn(),
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [VedicController],
      providers: [
        { provide: CalendarMonthCacheService, useValue: {} },
        VedicGrpcClient,
        { provide: JYOTISH_CLIENT, useValue: sdk },
        { provide: CustomerChartResolverService, useValue: identity },
        {
          provide: 'APP_CONFIG',
          useValue: { vedic: { grpcUnaryTimeoutMs: 1000 } },
        },
        {
          provide: ConfigService,
          useValue: new ConfigService({
            API_PREFIX: '/api/v1',
            NODE_ENV: 'test',
          }),
        },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({
        canActivate: (context) => {
          context.switchToHttp().getRequest().user = { userId: USER_ID };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    app.useGlobalInterceptors(new TransformInterceptor(new Reflector()));
    await app.init();
  });

  beforeEach(() => {
    jest.clearAllMocks();
    identity.getOrHeal.mockResolvedValue({
      customerId: 'customer-1',
      chartId: 'chart-1',
    });
    identity.resolveCurrentLocation.mockResolvedValue({
      currentLatitude: BODY.currentLatitude,
      currentLongitude: BODY.currentLongitude,
    });
  });

  afterAll(async () => {
    await app?.close();
  });

  it.each([
    { mode: 'western', available: true },
    { mode: 'vedic', available: true },
    { mode: 'western', available: false },
    { mode: 'western', available: true, exactInstants: true },
    { mode: 'vedic', available: true, exactInstants: true },
  ])(
    'preserves every window and field for mode=$mode, available=$available, exactInstants=$exactInstants',
    async ({ mode, available, exactInstants }) => {
      const result = {
        available,
        sunriseTime: '05:30',
        sunsetTime: '18:45',
        ...(exactInstants
          ? {
              sunriseAt: '2026-08-15T05:30:16.017+07:00',
              sunsetAt: '2026-08-15T18:45:43.250+07:00',
            }
          : {}),
        windows: [
          'Mixed',
          'NotRecommended',
          'HighlySuitable',
          'Caution',
          'Suitable',
        ].map((quality) => ({
          startTime: '08:00',
          endTime: exactInstants ? '08:00' : '09:00',
          ...(exactInstants
            ? {
                startAt: '2026-08-15T08:00:01.125+07:00',
                endAt: '2026-08-15T08:00:10.375+07:00',
              }
            : {}),
          quality,
          supportiveReasons: ['supportive reason'],
          cautionReasons: ['caution reason'],
          infoTags: ['neutral tag'],
          engineMetadata: { source: 'core' },
        })),
        engineMetadata: { version: 'fixture' },
      };
      sdk.muhurta.mockResolvedValue(result);

      const response = await request(app.getHttpServer())
        .post('/api/v1/vedic/muhurta')
        .send({ ...BODY, mode })
        .expect(200);

      expect(response.body).toEqual({
        success: true,
        message: 'OK',
        data: result,
      });
      expect(sdk.muhurta).toHaveBeenCalledWith(
        {
          ...BODY,
          mode,
          language: 'vi',
          customerId: 'customer-1',
          chartId: 'chart-1',
        },
        expect.objectContaining({ signal: expect.any(AbortSignal) }),
      );
    },
  );
});
