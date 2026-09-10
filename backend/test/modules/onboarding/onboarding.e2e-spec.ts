// @ts-nocheck
import { jest } from '@jest/globals';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { MikroORM } from '@mikro-orm/postgresql';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
import { TokenService } from '../../../src/common/security/services/token.service';
import { User } from '../../../src/modules/users/entities/user.entity';
import { UserOnboarding } from '../../../src/modules/onboarding/entities/user-onboarding.entity';
import { Interest } from '../../../src/modules/onboarding/entities/interest.entity';
import { Consent } from '../../../src/modules/onboarding/entities/consent.entity';
import { BirthData } from '../../../src/modules/identity/entities/birth-data.entity';
import { CustomerChartResolverService } from '../../../src/modules/identity/services/customer-chart-resolver.service';

const STAMP = Date.now();

const validBody = {
  name: 'Alice',
  gender: 'female',
  sexual_orientation: 'heterosexuality',
  selected_interest: 'career',
  birth_time_known: true,
  birth_date: '1990-01-01',
  birth_time: '10:30:00',
  birth_city: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  birth_latitude: 21.0285,
  birth_longitude: 105.8542,
  tos_accepted: true,
  finance_disclaimer_shown: true,
};

describe('Onboarding (e2e)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let identityMock: { bootstrap: jest.Mock };

  // One user per test case that needs its own onboarding_completed state.
  let userId: string;
  let token: string;
  let secondUserId: string;
  let secondToken: string;
  let noBirthTimeUserId: string;
  let noBirthTimeToken: string;
  const seededUserIds: string[] = [];

  async function createUser(em, suffix: string) {
    const user = em.create(
      User,
      {
        email: `e2e-onboarding-${suffix}-${STAMP}@example.com`,
        language: 'en',
      },
      { partial: true },
    );
    em.persist(user);
    await em.flush();
    seededUserIds.push(user.id);
    return user.id;
  }

  beforeAll(async () => {
    identityMock = {
      bootstrap: jest.fn(() =>
        Promise.resolve({
          customerId: 'cust-1',
          chartId: 'chart-1',
          chartResult: { planets: ['Sun'] },
        }),
      ),
    };

    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      // No real partner-API network call — return a fixed identity result.
      .overrideProvider(CustomerChartResolverService)
      .useValue(identityMock)
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    const em = orm.em.fork();
    userId = await createUser(em, 'main');
    secondUserId = await createUser(em, 'second');
    noBirthTimeUserId = await createUser(em, 'no-birth-time');

    const tokenService = app.get(TokenService);
    const mint = (sub: string, email: string) =>
      tokenService.generateToken({
        sub,
        email,
        type: 'employee',
        is_premium: false,
        trial_ends_at: null,
      });
    token = mint(userId, `e2e-onboarding-main-${STAMP}@example.com`);
    secondToken = mint(
      secondUserId,
      `e2e-onboarding-second-${STAMP}@example.com`,
    );
    noBirthTimeToken = mint(
      noBirthTimeUserId,
      `e2e-onboarding-no-birth-time-${STAMP}@example.com`,
    );
  });

  afterAll(async () => {
    const em = orm.em.fork();
    await em.nativeDelete(Consent, { userId: { $in: seededUserIds } });
    await em.nativeDelete(Interest, { userId: { $in: seededUserIds } });
    await em.nativeDelete(UserOnboarding, { userId: { $in: seededUserIds } });
    await em.nativeDelete(BirthData, { ownerUserId: { $in: seededUserIds } });
    await em.nativeDelete(User, { id: { $in: seededUserIds } });
    await app.close();
  });

  it('POST /api/v1/onboarding/complete (no JWT) -> 401', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/onboarding/complete')
      .send(validBody)
      .expect(401);
  });

  it('POST /api/v1/onboarding/complete with an invalid body -> 400', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/onboarding/complete')
      .set('Authorization', `Bearer ${token}`)
      .send({ ...validBody, tos_accepted: false })
      .expect(400);
  });

  it('POST /api/v1/onboarding/complete: writes rows and calls identity.bootstrap when birth_time_known=true', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/onboarding/complete')
      .set('Authorization', `Bearer ${token}`)
      .send(validBody)
      .expect(200);

    expect(res.body).toEqual({
      onboarding_completed: true,
      access_mode: 'life_map',
    });
    expect(identityMock.bootstrap).toHaveBeenCalledWith(
      userId,
      expect.objectContaining({ birthDate: '1990-01-01', birthCity: 'Hanoi' }),
    );

    const em = orm.em.fork();
    const onboarding = await em.findOne(UserOnboarding, { userId });
    expect(onboarding).not.toBeNull();
    const interest = await em.findOne(Interest, { userId });
    expect(interest?.interestKey).toBe('career');
    const consents = await em.find(Consent, { userId });
    expect(consents).toHaveLength(2);
    // PRIN-004 — birth_time_known=true never writes BirthData directly.
    const birthData = await em.findOne(BirthData, { ownerUserId: userId });
    expect(birthData).toBeNull();
  });

  it('birth-data-immutable: a second POST /api/v1/onboarding/complete is rejected with 403 AUTH-003', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/onboarding/complete')
      .set('Authorization', `Bearer ${token}`)
      .send(validBody)
      .expect(403);
  });

  it('POST /api/v1/onboarding/complete with birth_time_known=false: skips identity.bootstrap and writes BirthData directly', async () => {
    identityMock.bootstrap.mockClear();

    const res = await request(app.getHttpServer())
      .post('/api/v1/onboarding/complete')
      .set('Authorization', `Bearer ${noBirthTimeToken}`)
      .send({ ...validBody, birth_time_known: false, birth_time: undefined })
      .expect(200);

    expect(res.body).toMatchObject({
      onboarding_completed: true,
      access_mode: 'journal',
    });
    // The unknown-time path writes BirthData directly, then `complete()`
    // re-reads and surfaces it (no chartId/chartResult yet).
    expect(res.body.birthData).toMatchObject({
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      timeVerified: false,
    });
    expect(identityMock.bootstrap).not.toHaveBeenCalled();

    const em = orm.em.fork();
    const birthData = await em.findOne(BirthData, {
      ownerUserId: noBirthTimeUserId,
    });
    expect(birthData).not.toBeNull();
    expect(birthData?.birthTime).toBeNull();
  });

  it('PATCH /api/v1/users/me/preferences (no JWT) -> 401', async () => {
    await request(app.getHttpServer())
      .patch('/api/v1/users/me/preferences')
      .send({ preferred_interpretation_style: 'warm_friend' })
      .expect(401);
  });

  it('PATCH /api/v1/users/me/preferences: updates style/length without an IAP check, capped to brief on Free tier', async () => {
    const res = await request(app.getHttpServer())
      .patch('/api/v1/users/me/preferences')
      .set('Authorization', `Bearer ${secondToken}`)
      .send({
        preferred_interpretation_style: 'poetic_storyteller',
        preferred_interpretation_length: 'deep',
      })
      .expect(200);

    expect(res.body).toEqual({
      preferred_interpretation_style: 'poetic_storyteller',
      // No subscription row for this user -> Free tier -> capped to brief.
      preferred_interpretation_length: 'brief',
    });
  });

  it('old-onboarding-route-gone: POST /api/v1/users/onboarding no longer exists (404)', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/users/onboarding')
      .set('Authorization', `Bearer ${secondToken}`)
      .send({ self_description: 'x'.repeat(60) })
      .expect(404);
  });
});
