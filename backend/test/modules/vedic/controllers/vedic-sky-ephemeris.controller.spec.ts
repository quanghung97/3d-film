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
import { VedicSkyEphemerisController } from '@/modules/vedic/controllers/vedic-sky-ephemeris.controller';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';

const PATH = '/api/v1/vedic/sky-ephemeris';
const BODY = { atUtcMs: Date.parse('2026-12-04T03:00:00Z'), includeTimeline: true };
const SKY = { frame: 'geocentric-ecliptic', zodiac: 'lahiri', samples: [] };

describe('Astara Film sky REST bridge', () => {
  let app;
  let fetchCore;

  beforeAll(async () => {
    fetchCore = jest.spyOn(global, 'fetch');
    const moduleRef = await Test.createTestingModule({
      controllers: [VedicSkyEphemerisController],
      providers: [
        VedicRestClient,
        {
          provide: 'APP_CONFIG',
          useValue: { vedic: {
            restBaseUrl: 'http://core.test/api/v1',
            partnerApiKey: 'sky-partner-key',
            restTimeoutMs: 1000,
          } },
        },
        { provide: ConfigService, useValue: new ConfigService({ NODE_ENV: 'test' }) },
      ],
    }).overrideGuard(JwtAuthGuard).useValue({
      canActivate(context) {
        if (context.switchToHttp().getRequest().headers.authorization !== 'Bearer app-token') {
          throw new UnauthorizedException();
        }
        return true;
      },
    }).compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    app.useGlobalInterceptors(new TransformInterceptor(new Reflector()));
    app.useGlobalFilters(new AllExceptionsFilter(
      { error: jest.fn(), warn: jest.fn() },
      { translate: (key) => key },
    ));
    await app.init();
  });

  beforeEach(() => {
    fetchCore.mockReset().mockImplementation(async () => Response.json(SKY));
  });

  afterAll(async () => {
    await app?.close();
    fetchCore?.mockRestore();
  });

  const read = (body = BODY) => request(app.getHttpServer())
    .post(PATH).set('Authorization', 'Bearer app-token').send(body);

  it('uses the server partner key and forwards only the sky request', async () => {
    const response = await read().expect(200);
    expect(response.body).toEqual({ success: true, message: 'OK', data: SKY });
    expect(fetchCore).toHaveBeenCalledWith(
      'http://core.test/api/v1/partner/ephemeris/sky',
      expect.objectContaining({
        method: 'POST',
        headers: { Authorization: 'Bearer sky-partner-key', 'Content-Type': 'application/json' },
        body: JSON.stringify(BODY),
        signal: expect.any(AbortSignal),
      }),
    );
  });

  it('requires an authenticated mobile session', async () => {
    await request(app.getHttpServer()).post(PATH).send(BODY).expect(401);
    expect(fetchCore).not.toHaveBeenCalled();
  });

  it.each([
    { ...BODY, chartId: 'personal-data' },
    { ...BODY, includeTimeline: 'false' },
    { ...BODY, atUtcMs: BODY.atUtcMs + 0.5 },
    { ...BODY, atUtcMs: Date.parse('2400-01-01T00:00:00Z') },
    { atUtcMs: BODY.atUtcMs },
  ])('rejects malformed input before calling Core', async (body) => {
    await read(body).expect(400);
    expect(fetchCore).not.toHaveBeenCalled();
  });

  it.each([429, 503, 504])('preserves the actionable Core status %i', async (status) => {
    fetchCore.mockImplementation(async () => Response.json({
      code: 'internal', error: 'upstream detail',
    }, { status }));
    const response = await read().expect(status);
    expect(response.body.error.code).toBe(status === 429 ? 'QUOTA-001' : 'SRV-001');
    expect(response.body.message).not.toContain('upstream detail');
  });
});
