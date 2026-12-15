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
import { seedAuthSession } from '../../support/auth-session.helper';

const STAMP = Date.now();

const checkpointBodies = {
  profile: {
    checkpoint: 'profile',
    name: 'Alice',
    gender: 'female',
  },
  birthDate: { checkpoint: 'birthDate', birth_date: '1990-01-01' },
  birthPlace: {
    checkpoint: 'birthPlace',
    birth_city: 'Hanoi',
    timezone: 'Asia/Ho_Chi_Minh',
    birth_latitude: 21.0285,
    birth_longitude: 105.8542,
  },
  preferences: {
    checkpoint: 'preferences',
    selected_interest: 'career',
    reading_voice: 'beginner_friendly',
  },
  readingLength: { checkpoint: 'readingLength', reading_length: 'brief' },
  consent: {
    checkpoint: 'consent',
    tos_accepted: true,
    finance_disclaimer_shown: true,
  },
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

  async function submitCheckpoint(
    authToken: string,
    body: Record<string, unknown>,
  ) {
    return request(app.getHttpServer())
      .patch('/api/v1/onboarding')
      .set('Authorization', 'Bearer ' + authToken)
      .send(body)
      .expect(200);
  }

  async function completeOnboarding(authToken: string, timeKnown: boolean) {
    const profile = await submitCheckpoint(authToken, checkpointBodies.profile);
    expect(profile.body).toMatchObject({
      success: true,
      data: { next_required_checkpoint: 'birthDate' },
    });
    expect(profile.body.data).not.toHaveProperty('sexual_orientation');
    await submitCheckpoint(authToken, checkpointBodies.birthDate);
    await submitCheckpoint(authToken, checkpointBodies.birthPlace);
    await submitCheckpoint(authToken, {
      checkpoint: 'birthTimeKnowledge',
      birth_time_knowledge: timeKnown ? 'known' : 'unknown',
    });
    if (timeKnown) {
      await submitCheckpoint(authToken, {
        checkpoint: 'birthTime',
        birth_time: '10:30:00',
      });
    }
    await submitCheckpoint(authToken, checkpointBodies.preferences);
    await submitCheckpoint(authToken, checkpointBodies.readingLength);
    return submitCheckpoint(authToken, checkpointBodies.consent);
  }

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

    // Each caller needs its own live auth_sessions row: enforcement
    // matches the token's `sid` against one, so an absent session 401s.
    const mint = async (sub: string, email: string) =>
      (
        await seedAuthSession(app, orm.em.fork(), {
          userId: sub,
          email: email,
          label: 'e2e-onboarding',
        })
      ).token;
    token = await mint(userId, `e2e-onboarding-main-${STAMP}@example.com`);
    secondToken = await mint(
      secondUserId,
      `e2e-onboarding-second-${STAMP}@example.com`,
    );
    noBirthTimeToken = await mint(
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

  it('PATCH /api/v1/onboarding (no JWT) -> 401', async () => {
    await request(app.getHttpServer())
      .patch('/api/v1/onboarding')
      .send(checkpointBodies.profile)
      .expect(401);
  });

  it('PATCH /api/v1/onboarding rejects an invalid profile checkpoint with 400', async () => {
    await request(app.getHttpServer())
      .patch('/api/v1/onboarding')
      .set('Authorization', 'Bearer ' + token)
      .send({ checkpoint: 'profile', name: '' })
      .expect(400);
  });

  it('PATCH /api/v1/onboarding still requires gender', async () => {
    await request(app.getHttpServer())
      .patch('/api/v1/onboarding')
      .set('Authorization', 'Bearer ' + token)
      .send({ checkpoint: 'profile', name: 'Alice' })
      .expect(400);
  });

  it('PATCH /api/v1/onboarding rejects removed orientation input', async () => {
    await request(app.getHttpServer())
      .patch('/api/v1/onboarding')
      .set('Authorization', 'Bearer ' + token)
      .send({ ...checkpointBodies.profile, sexual_orientation: 'queer' })
      .expect(400);
  });

  it('PATCH /api/v1/onboarding hydrates a bundled consent payload without orientation', async () => {
    const id = await createUser(orm.em.fork(), 'bundled-consent');
    const session = await seedAuthSession(app, orm.em.fork(), {
      userId: id,
      email: `e2e-onboarding-bundled-consent-${STAMP}@example.com`,
      label: 'e2e-onboarding-bundled-consent',
    });
    const res = await submitCheckpoint(session.token, {
      ...checkpointBodies.profile,
      ...checkpointBodies.birthDate,
      ...checkpointBodies.birthPlace,
      birth_time_knowledge: 'unknown',
      ...checkpointBodies.preferences,
      ...checkpointBodies.readingLength,
      ...checkpointBodies.consent,
    });

    expect(res.body.data.user).toMatchObject({
      name: 'Alice',
      gender: 'female',
      has_completed_onboarding: true,
      next_required_checkpoint: null,
      access_mode: 'journal',
    });
    expect(res.body.data.user).not.toHaveProperty('sexual_orientation');
  });

  it('PATCH /api/v1/onboarding completes the known-time checkpoint flow and issues a full session', async () => {
    const res = await completeOnboarding(token, true);

    expect(res.body.data).toMatchObject({
      access_token: expect.any(String),
      refresh_token: expect.any(String),
      user: {
        has_completed_onboarding: true,
        access_mode: 'life_map',
        birth_hour: 10,
        birth_minute: 30,
      },
    });
    expect(res.body.data.user).not.toHaveProperty('sexual_orientation');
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
    const birthData = await em.findOne(BirthData, { ownerUserId: userId });
    expect(birthData).toMatchObject({
      birthDate: '1990-01-01',
      birthTime: '10:30:00',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      timeVerified: true,
    });
  });

  it('rejects a consent checkpoint after onboarding is complete with 403 AUTH-003', async () => {
    await request(app.getHttpServer())
      .patch('/api/v1/onboarding')
      .set('Authorization', 'Bearer ' + token)
      .send(checkpointBodies.consent)
      .expect(403);
  });

  it('PATCH /api/v1/onboarding completes the unknown-time branch with a provisional chart', async () => {
    identityMock.bootstrap.mockClear();

    const res = await completeOnboarding(noBirthTimeToken, false);

    expect(res.body.data).toMatchObject({
      access_token: expect.any(String),
      refresh_token: expect.any(String),
      user: {
        has_completed_onboarding: true,
        access_mode: 'journal',
        birth_hour: null,
        birth_minute: null,
      },
    });
    expect(identityMock.bootstrap).toHaveBeenCalledWith(
      noBirthTimeUserId,
      expect.objectContaining({ birthTime: '00:00:00' }),
    );

    const em = orm.em.fork();
    const birthData = await em.findOne(BirthData, {
      ownerUserId: noBirthTimeUserId,
    });
    expect(birthData).toMatchObject({
      birthDate: '1990-01-01',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      timeVerified: false,
    });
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

    expect(res.body.data).toEqual({
      preferred_interpretation_style: 'poetic_storyteller',
      // No subscription row for this user -> Free tier -> capped to brief.
      preferred_interpretation_length: 'brief',
    });
  });

  it('old-onboarding-route-gone: POST /api/v1/onboarding/complete no longer exists (404)', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/onboarding/complete')
      .set('Authorization', `Bearer ${secondToken}`)
      .send(checkpointBodies.profile)
      .expect(404);
  });
});
