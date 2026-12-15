// @ts-nocheck
import { CalendarMonthCacheService } from '@/modules/vedic/services/calendar-month-cache.service';
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import request from 'supertest';

import { configureApp } from '@/app.setup';
import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { OnboardingController } from '@/modules/onboarding/controllers/onboarding.controller';
import { OnboardingService } from '@/modules/onboarding/services/onboarding.service';
import { BirthPlaceSearchService } from '@/modules/onboarding/services/birth-place-search.service';
import { UpdateOnboardingDto } from '@/modules/onboarding/dto';
import { SynastryController } from '@/modules/synastry/controllers/synastry.controller';
import { SynastryService } from '@/modules/synastry/services/synastry.service';
import { SynastryWalletService } from '@/modules/synastry/services/synastry-wallet.service';
import { SynastryStreamService } from '@/modules/synastry/services/synastry-stream.service';
import { CreateProfileDto, SynastryProfileDto } from '@/modules/synastry/dto';
import { VedicController } from '@/modules/vedic/controllers/vedic.controller';
import { VedicGrpcClient } from '@/modules/vedic/services/vedic-grpc-client.service';
import { CheckCuspDto } from '@/modules/vedic/dto';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';

// Database-free HTTP contract coverage: real controllers and production validation,
// with service boundaries and authentication explicitly replaced by test doubles.
describe('Orientation-free HTTP contracts (no database)', () => {
  let app;
  const userId = '11111111-1111-1111-1111-111111111111';
  const profile = { checkpoint: 'profile', name: 'Alice', gender: 'other' };
  const partner = {
    name: 'Partner',
    birthDate: '1992-04-18',
    birthTime: '07:30:00',
    birthCity: 'Hanoi',
    timezone: 'Asia/Ho_Chi_Minh',
    latitude: 21.0285,
    longitude: 105.8542,
    gender: 'other',
  };
  const probe = {
    date: '1990-01-01',
    knownTime: '10:30:00',
    place: 'Hanoi',
    gender: 'other',
  };
  const onboarding = { update: jest.fn() };
  const synastry = { createProfile: jest.fn() };
  const vedic = { checkCusp: jest.fn() };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [OnboardingController, SynastryController, VedicController],
      providers: [
        { provide: CalendarMonthCacheService, useValue: {} },
        {
          provide: ConfigService,
          useValue: {
            get: (key, fallback) => (key === 'NODE_ENV' ? 'test' : fallback),
          },
        },
        { provide: OnboardingService, useValue: onboarding },
        { provide: BirthPlaceSearchService, useValue: {} },
        { provide: SynastryService, useValue: synastry },
        { provide: SynastryWalletService, useValue: {} },
        { provide: SynastryStreamService, useValue: {} },
        { provide: VedicGrpcClient, useValue: vedic },
        { provide: CustomerChartResolverService, useValue: {} },
      ],
    })
      .overrideGuard(JwtAuthGuard)
      .useValue({
        canActivate: (context) => {
          context.switchToHttp().getRequest().user = { userId };
          return true;
        },
      })
      .compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    await app.init();
  });

  beforeEach(() => {
    jest.clearAllMocks();
    onboarding.update.mockResolvedValue({
      next_required_checkpoint: 'birthDate',
    });
    synastry.createProfile.mockResolvedValue(
      SynastryProfileDto.fromEntity({
        ...partner,
        id: 'p1',
        sexualOrientation: 'other',
        status: 'active',
        astrologyMode: 'western',
        createdAt: new Date(),
      }),
    );
    vedic.checkCusp.mockResolvedValue({
      needsQa: false,
      ascSign: 'Aries',
      confidenceTier: 'Very High',
    });
  });

  afterAll(async () => {
    await app?.close();
  });

  it('accepts Profile name plus other gender without orientation', async () => {
    await request(app.getHttpServer())
      .patch('/api/v1/onboarding')
      .send(profile)
      .expect(200);
    expect(onboarding.update).toHaveBeenCalledWith(
      userId,
      expect.objectContaining(profile),
    );
    expect(onboarding.update.mock.calls[0][1]).not.toHaveProperty(
      'sexual_orientation',
    );
  });

  it('accepts a bundled consent request without orientation', async () => {
    const body = {
      ...profile,
      checkpoint: 'consent',
      birth_date: '1990-01-01',
      birth_city: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      birth_time_knowledge: 'unknown',
      selected_interest: 'career',
      reading_voice: 'warm_friend',
      reading_length: 'brief',
      tos_accepted: true,
      finance_disclaimer_shown: true,
    };
    await request(app.getHttpServer())
      .patch('/api/v1/onboarding')
      .send(body)
      .expect(200);
    expect(onboarding.update).toHaveBeenCalledWith(
      userId,
      expect.objectContaining(body),
    );
  });

  it('accepts an other-gender synastry profile and omits legacy storage orientation from the response', async () => {
    const response = await request(app.getHttpServer())
      .post('/api/v1/synastry/profiles')
      .send(partner)
      .expect(201);
    expect(synastry.createProfile.mock.calls[0][1]).not.toHaveProperty(
      'sexualOrientation',
    );
    expect(response.body).not.toHaveProperty('sexualOrientation');
    expect(response.body.gender).toBe('other');
  });

  it('accepts check-cusp without orientation and omits the field from the forwarded request', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/vedic/check-cusp')
      .send(probe)
      .expect(200);
    expect(vedic.checkCusp.mock.calls[0][0]).not.toHaveProperty(
      'sexualOrientation',
    );
  });

  it.each([
    [
      'patch',
      '/api/v1/onboarding',
      profile,
      onboarding.update,
      'sexual_orientation',
    ],
    [
      'post',
      '/api/v1/synastry/profiles',
      partner,
      synastry.createProfile,
      'sexualOrientation',
    ],
    [
      'post',
      '/api/v1/vedic/check-cusp',
      probe,
      vedic.checkCusp,
      'sexualOrientation',
    ],
  ])(
    'rejects removed orientation input at %s %s',
    async (method, path, body, handler, field) => {
      await request(app.getHttpServer())
        [method](path)
        .send({ ...body, [field]: 'other' })
        .expect(400);
      expect(handler).not.toHaveBeenCalled();
    },
  );

  it.each([
    ['patch', '/api/v1/onboarding', profile, onboarding.update],
    ['post', '/api/v1/synastry/profiles', partner, synastry.createProfile],
    ['post', '/api/v1/vedic/check-cusp', probe, vedic.checkCusp],
  ])(
    'still requires valid gender at %s %s',
    async (method, path, body, handler) => {
      const { gender, ...withoutGender } = body;
      for (const invalid of [withoutGender, { ...body, gender: 'unknown' }]) {
        await request(app.getHttpServer())
          [method](path)
          .send(invalid)
          .expect(400);
      }
      expect(handler).not.toHaveBeenCalled();
    },
  );

  it('omits orientation from generated request and response schemas', () => {
    const document = SwaggerModule.createDocument(
      app,
      new DocumentBuilder().build(),
      {
        extraModels: [
          UpdateOnboardingDto,
          CreateProfileDto,
          SynastryProfileDto,
          CheckCuspDto,
        ],
      },
    );
    for (const [name, field] of [
      ['UpdateOnboardingDto', 'sexual_orientation'],
      ['CreateProfileDto', 'sexualOrientation'],
      ['SynastryProfileDto', 'sexualOrientation'],
      ['CheckCuspDto', 'sexualOrientation'],
    ]) {
      expect(document.components.schemas[name].properties).not.toHaveProperty(
        field,
      );
    }
  });
});
