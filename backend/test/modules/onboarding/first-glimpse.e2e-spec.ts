// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import { TransformInterceptor } from '@common/interceptors';
import request from 'supertest';
import { configureApp } from '@/app.setup';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { OnboardingController } from '@/modules/onboarding/controllers/onboarding.controller';
import { OnboardingService } from '@/modules/onboarding/services/onboarding.service';
import { BirthPlaceSearchService } from '@/modules/onboarding/services/birth-place-search.service';

describe('First Glimpse read contract', () => {
  let app;
  const service = { getFirstGlimpse: jest.fn() };
  beforeAll(async () => {
    const module = await Test.createTestingModule({
      controllers: [OnboardingController],
      providers: [
        {
          provide: ConfigService,
          useValue: { get: (_, fallback) => fallback },
        },
        { provide: OnboardingService, useValue: service },
        { provide: BirthPlaceSearchService, useValue: {} },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({
        canActivate: (context) => {
          const req = context.switchToHttp().getRequest();
          if (!req.headers.authorization) return false;
          req.user = { userId: 'authenticated-owner' };
          return true;
        },
      })
      .compile();
    app = module.createNestApplication();
    configureApp(app);
    app.useGlobalInterceptors(new TransformInterceptor(new Reflector()));
    await app.init();
  });
  afterAll(async () => app?.close());
  it('retrieves completed onboarding signatures for the authenticated owner only', async () => {
    service.getFirstGlimpse.mockResolvedValue({
      signatures: [{ id: 's1', insight: 'Reading', question: 'Question?' }],
    });
    const response = await request(app.getHttpServer())
      .get('/api/v1/onboarding/first-glimpse?userId=another-account')
      .set('Authorization', 'Bearer fixture')
      .expect(200);
    expect(response.body.data.signatures[0].id).toBe('s1');
    expect(service.getFirstGlimpse).toHaveBeenCalledWith('authenticated-owner');
  });
  it('does not expose signatures without authentication', async () => {
    service.getFirstGlimpse.mockClear();
    await request(app.getHttpServer())
      .get('/api/v1/onboarding/first-glimpse')
      .expect(403);
    expect(service.getFirstGlimpse).not.toHaveBeenCalled();
  });
});
