// @ts-nocheck
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { MikroORM } from '@mikro-orm/postgresql';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
import { TokenService } from '../../../src/common/security/services/token.service';
import { User } from '../../../src/modules/users/entities/user.entity';
import { UserProfile } from '../../../src/modules/users/entities/user-profile.entity';

const TEST_EMAIL = `e2e-users-${Date.now()}@example.com`;

describe('Users — onboarding / config (e2e)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let token: string;
  let userId: string;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    // Create a real USER row + mint a real JWT for it.
    const em = orm.em.fork();
    const user = em.create(
      User,
      {
        email: TEST_EMAIL,
        authProvider: 'google',
        providerUserId: `e2e-users-${Date.now()}`,
        language: 'en',
      },
      { partial: true },
    );
    em.persist(user);
    await em.flush();
    userId = user.id;

    const tokenService = app.get(TokenService);
    token = tokenService.generateToken({
      sub: userId,
      email: TEST_EMAIL,
      type: 'employee',
      is_premium: false,
      trial_ends_at: null,
    });
  });

  afterAll(async () => {
    const em = orm.em.fork();
    await em.nativeDelete(UserProfile, { userId });
    await em.nativeDelete(User, { id: userId });
    await app.close();
  });

  it('GET /api/v1/config/app (no JWT) → 200 documented shape', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/config/app')
      .expect(200);

    expect(res.body).toEqual({
      default_language: 'en',
      min_app_version: '1.0.0',
      feature_flags: {},
    });
  });

  it('POST /api/v1/users/onboarding (valid JWT + body) → 200 and stores ciphertext at rest', async () => {
    const selfDescription =
      'I am a thoughtful person who values growth, kindness, and creativity in daily life.';
    expect(selfDescription.length).toBeGreaterThanOrEqual(50);

    const res = await request(app.getHttpServer())
      .post('/api/v1/users/onboarding')
      .set('Authorization', `Bearer ${token}`)
      .send({
        self_description: selfDescription,
      })
      .expect(200);

    expect(res.body).toMatchObject({ status: 'onboarding_saved' });
    expect(typeof res.body.profile_id).toBe('string');

    // Encryption-at-rest: read raw self_description column from Postgres.
    const rows: Array<{ self_description: string }> = await orm.em
      .getConnection()
      .execute('select self_description from user_profiles where user_id = ?', [
        userId,
      ]);
    expect(rows).toHaveLength(1);
    expect(rows[0].self_description).not.toBe(selfDescription);
    expect(rows[0].self_description).not.toContain(selfDescription);
    expect(rows[0].self_description.split(':')).toHaveLength(3);
  });

  it('POST /api/v1/users/onboarding with a too-short self_description → 400 VAL-004', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/users/onboarding')
      .set('Authorization', `Bearer ${token}`)
      .send({
        self_description: 'too short',
      })
      .expect(400);

    expect(res.body).toMatchObject({ code: 'VAL-004' });
  });

  it('POST /api/v1/users/onboarding with self_description omitted → 200', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/users/onboarding')
      .set('Authorization', `Bearer ${token}`)
      .send({})
      .expect(200);

    expect(res.body).toMatchObject({ status: 'onboarding_saved' });
    expect(typeof res.body.profile_id).toBe('string');

    const rows: Array<{ self_description: string | null }> = await orm.em
      .getConnection()
      .execute('select self_description from user_profiles where user_id = ?', [
        userId,
      ]);
    expect(rows).toHaveLength(1);
    expect(rows[0].self_description).toBeNull();
  });

  it('POST /api/v1/users/onboarding without a JWT → 401', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/users/onboarding')
      .send({
        self_description: 'x'.repeat(60),
      })
      .expect(401);
  });
});
