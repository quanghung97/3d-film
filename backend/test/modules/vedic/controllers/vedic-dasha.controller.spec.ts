// @ts-nocheck
import { jest } from '@jest/globals';
import { UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import request from 'supertest';

import { configureApp } from '@/app.setup';
import { AllExceptionsFilter } from '@common/filters';
import { TransformInterceptor } from '@common/interceptors';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { VedicDashaController } from '@/modules/vedic/controllers/vedic-dasha.controller';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';

const BODY = {
  antarPlanet: 'North Node',
  antarStartDate: '2026-05-09',
  antarEndDate: '2028-08-14',
  mode: 'western',
};
const RESULT = {
  pratyantardasas: [
    { planet: 'North Node', startDate: '2026-05-09', endDate: '2026-09-10' },
  ],
};
const PATH = '/api/v1/vedic/pratyantardasha';

describe('Lifelight Pratyantardasha HTTP contract', () => {
  let app;
  const originalFetch = global.fetch;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [VedicDashaController],
      providers: [
        VedicRestClient,
        {
          provide: 'APP_CONFIG',
          useValue: {
            vedic: {
              restBaseUrl: 'http://core.test/api/v1',
              partnerApiKey: 'sk_partner_test',
              restTimeoutMs: 1000,
            },
          },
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
          if (
            context.switchToHttp().getRequest().headers.authorization !==
            'Bearer user-test-token'
          ) {
            throw new UnauthorizedException();
          }
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    app.useGlobalInterceptors(new TransformInterceptor(new Reflector()));
    app.useGlobalFilters(
      new AllExceptionsFilter(
        { error: jest.fn(), warn: jest.fn() },
        { translate: (key) => key },
      ),
    );
    await app.init();
  });

  beforeEach(() => {
    global.fetch = jest
      .fn()
      .mockResolvedValue({ ok: true, json: async () => RESULT });
  });

  afterAll(async () => {
    await app?.close();
    global.fetch = originalFetch;
  });

  it('returns core periods in the first-party envelope and keeps the partner key on the server', async () => {
    const response = await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send(BODY)
      .expect(200);
    expect(response.body).toEqual({
      success: true,
      message: 'OK',
      data: RESULT,
    });
    expect(global.fetch).toHaveBeenCalledWith(
      'http://core.test/api/v1/partner/dasha/pratyantardasha',
      expect.objectContaining({
        method: 'POST',
        headers: expect.objectContaining({
          Authorization: 'Bearer sk_partner_test',
        }),
        body: JSON.stringify(BODY),
      }),
    );
  });

  it.each([
    { antarPlanet: 'Pluto' },
    { antarPlanet: null },
    { antarStartDate: '2026-02-30' },
    { antarEndDate: null },
    { mode: 'unknown' },
    { chartId: 'unexpected' },
  ])('rejects invalid input %j before calling core', async (overrides) => {
    const response = await request(app.getHttpServer())
      .post(PATH)
      .set('Authorization', 'Bearer user-test-token')
      .send({ ...BODY, ...overrides })
      .expect(400);
    expect(response.body.error.code).toBe('VAL-001');
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it('requires the end-user JWT', async () => {
    await request(app.getHttpServer()).post(PATH).send(BODY).expect(401);
    expect(global.fetch).not.toHaveBeenCalled();
  });

  it.each([
    [400, 400, 'VAL-001'],
    [429, 429, 'QUOTA-001'],
    [401, 502, 'SRV-001'],
    [503, 502, 'SRV-001'],
    [504, 504, 'SRV-001'],
  ])(
    'maps upstream %s to HTTP %s with code %s',
    async (upstreamStatus, status, code) => {
      global.fetch.mockResolvedValue({
        ok: false,
        status: upstreamStatus,
        text: async () => JSON.stringify({ error: 'Upstream failure', code }),
      });
      const response = await request(app.getHttpServer())
        .post(PATH)
        .set('Authorization', 'Bearer user-test-token')
        .send(BODY)
        .expect(status);
      expect(response.body.success).toBe(false);
      expect(response.body.error.code).toBe(code);
    },
  );
});
