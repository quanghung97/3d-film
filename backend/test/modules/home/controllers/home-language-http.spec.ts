// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { EntityManager } from '@mikro-orm/postgresql';
import { getLoggerToken } from 'nestjs-pino';
import request from 'supertest';

import { configureApp } from '@/app.setup';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { HomeController } from '@/modules/home/controllers/home.controller';
import { HomeService } from '@/modules/home/services/home.service';
import { UpcomingTransitsService } from '@/modules/home/services/upcoming-transits.service';
import { TransitNewsService } from '@/modules/home/services/transit-news.service';
import { LifeMapService } from '@/modules/life-map/services/life-map.service';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';

describe('Home upcoming-transits language HTTP contract', () => {
  let app;
  let user;
  const upcomingTransits = jest.fn();

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [HomeController],
      providers: [
        HomeService,
        UpcomingTransitsService,
        {
          provide: EntityManager,
          useValue: {
            findOne: jest.fn((entity) =>
              Promise.resolve(
                entity === BirthData
                  ? { customerId: 'cust-1', chartId: 'chart-1' }
                  : user,
              ),
            ),
          },
        },
        { provide: LifeMapService, useValue: {} },
        { provide: TransitNewsService, useValue: {} },
        { provide: VedicGrpcClient, useValue: { upcomingTransits } },
        {
          provide: getLoggerToken(UpcomingTransitsService.name),
          useValue: { warn: jest.fn(), error: jest.fn() },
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
          context.switchToHttp().getRequest().user = { id: 'u1' };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    await app.init();
  });

  beforeEach(() => {
    user = { id: 'u1', language: 'en' };
    upcomingTransits.mockReset().mockResolvedValue({
      cards: [],
      nextCursor: '',
      asOfUtc: '2026-10-04T00:00:00.000Z',
    });
  });

  afterAll(async () => {
    await app.close();
  });

  it.each([
    [{ language: 'vi' }, 'en', 'vi'],
    [{ language: 'en' }, 'vi', 'en'],
    [{}, 'vi', 'vi'],
    [{}, 'fr', 'en'],
    [{}, undefined, 'en'],
  ])(
    'resolves query %j over profile %s to %s',
    async (query, profile, expected) => {
      user.language = profile;

      const res = await request(app.getHttpServer())
        .get('/api/v1/home/upcoming-transits')
        .query(query)
        .expect(200);

      expect(upcomingTransits).toHaveBeenCalledWith(
        expect.objectContaining({ language: expected }),
      );
      expect(res.body).toEqual({
        cards: [],
        asOf: '2026-10-04T00:00:00.000Z',
        empty: true,
      });
    },
  );

  it.each([
    { language: 'fr' },
    { language: '' },
    { language: 'VI' },
    { language: ['en', 'vi'] },
    { unexpected: 'vi' },
  ])(
    'rejects invalid whole-query input %j before the partner call',
    async (query) => {
      await request(app.getHttpServer())
        .get('/api/v1/home/upcoming-transits')
        .query(query)
        .expect(400);

      expect(upcomingTransits).not.toHaveBeenCalled();
    },
  );
});
