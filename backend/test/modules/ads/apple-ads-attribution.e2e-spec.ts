// @ts-nocheck
import { UnauthorizedException, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import request from 'supertest';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { AppleAdsAttributionController } from '@/modules/ads/controllers/apple-ads-attribution.controller';
import { AppleAdsAttribution } from '@/modules/ads/entities/apple-ads-attribution.entity';
import { AppleAdServicesClient } from '@/modules/ads/services/apple-ad-services-client.service';
import { AppleAdsAttributionService } from '@/modules/ads/services/apple-ads-attribution.service';

describe('Apple Ads attribution HTTP contract', () => {
  const path = '/api/v1/ads/apple-attribution';
  const userId = '00000000-0000-4000-8000-000000000001';
  const body = {
    installationId: '00000000-0000-4000-8000-000000000002',
    attributionToken: 'dGVzdC10b2tlbg==',
  };
  const exchange = jest.fn();
  const findOne = jest.fn();
  const upsert = jest.fn();
  let app;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [AppleAdsAttributionController],
      providers: [
        AppleAdsAttributionService,
        { provide: AppleAdServicesClient, useValue: { exchange } },
        { provide: EntityManager, useValue: { findOne, upsert } },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({
        canActivate(context) {
          const req = context.switchToHttp().getRequest();
          if (req.headers.authorization !== 'Bearer app-test-session') {
            throw new UnauthorizedException();
          }
          req.user = { userId };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    app.setGlobalPrefix('/api/v1');
    app.useGlobalPipes(
      new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true }),
    );
    await app.init();
  });

  beforeEach(() => {
    jest.resetAllMocks();
    findOne.mockResolvedValue(null);
  });

  afterAll(async () => {
    await app?.close();
  });

  const submit = (payload = body) =>
    request(app.getHttpServer())
      .post(path)
      .set('Authorization', 'Bearer app-test-session')
      .send(payload);

  it('rejects unauthenticated and invalid requests before the Apple exchange', async () => {
    await request(app.getHttpServer()).post(path).send(body).expect(401);
    await submit({ ...body, installationId: 'invalid' }).expect(400);
    await submit({ ...body, attributionToken: 'bad token!' }).expect(400);
    await submit({ ...body, userId }).expect(400);
    expect(exchange).not.toHaveBeenCalled();
  });

  it('persists the Apple result with the authenticated owner and no raw token', async () => {
    exchange.mockResolvedValue({ attributed: true, campaignId: '456' });
    const response = await submit().expect(204);
    expect(response.text).toBe('');
    expect(exchange).toHaveBeenCalledWith(body.attributionToken);
    expect(upsert).toHaveBeenCalledWith(
      AppleAdsAttribution,
      {
        userId,
        installationId: body.installationId,
        attributed: true,
        campaignId: '456',
      },
      { onConflictFields: ['installationId'], onConflictAction: 'ignore' },
    );
  });

  it('skips Apple when an installation already has an attribution result', async () => {
    findOne.mockResolvedValue({ id: 'recorded' });
    await submit().expect(204);
    expect(exchange).not.toHaveBeenCalled();
    expect(upsert).not.toHaveBeenCalled();
  });
});
