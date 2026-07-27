// @ts-nocheck
import { jest } from '@jest/globals';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { MikroORM } from '@mikro-orm/postgresql';
import Redis from 'ioredis';
import request from 'supertest';
import { App } from 'supertest/types';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
import { SocialVerifierService } from '../../../src/modules/auth/services/social-verifier.service';
import { AppException } from '../../../src/common/exceptions';
import { User } from '../../../src/modules/users/entities/user.entity';
import { NotificationSetting } from '../../../src/modules/users/entities/notification-setting.entity';

// Unique email per run so reruns against the real DB stay green.
const TEST_EMAIL = `e2e-auth-${Date.now()}@example.com`;

describe('Auth — POST /api/v1/auth/social (e2e)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  const verifierMock = { verify: jest.fn() };

  beforeAll(async () => {
    // Reset the per-IP throttle window so the functional cases are deterministic
    // across reruns (the throttler shares counters in Redis; the QUOTA-001
    // mapping itself is covered in a focused unit test).
    const redis = new Redis({ host: 'localhost', port: 6379 });
    const keys = await redis.keys('throttle:*');
    if (keys.length) await redis.del(...keys);
    await redis.quit();

    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      // No real provider network calls — return a fixed identity.
      .overrideProvider(SocialVerifierService)
      .useValue(verifierMock)
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    // Ensure the USER / NOTIFICATION_SETTING tables exist (no migrations wired
    // in the foundation). update() is idempotent — safe to run every boot.
    orm = app.get(MikroORM);
    await orm.em.getConnection().execute(`
      do $$
      begin
        if to_regclass('public.user') is not null then
          alter table "user" add column if not exists "provider_user_id" varchar(255) null;
          update "user" set "provider_user_id" = 'legacy:' || "id"::text where "provider_user_id" is null;
          alter table "user" alter column "provider_user_id" set not null;
          alter table "user" alter column "email" drop not null;
          create index if not exists "user_email_index" on "user" ("email");
          if not exists (
            select 1 from pg_constraint where conname = 'user_auth_provider_provider_user_id_unique'
          ) then
            alter table "user" add constraint "user_auth_provider_provider_user_id_unique" unique ("auth_provider", "provider_user_id");
          end if;
        end if;
      end $$;
    `);
    await orm.schema.update();
  });

  beforeEach(async () => {
    const redis = new Redis({ host: 'localhost', port: 6379 });
    const keys = await redis.keys('throttle:*');
    if (keys.length) await redis.del(...keys);
    await redis.quit();
  });

  afterAll(async () => {
    // Clean up rows created by these cases so reruns stay deterministic. Delete
    // NOTIFICATION_SETTING rows first (avoid orphan accumulation), then USER rows.
    const em = orm.em.fork();
    const created = await em.find(
      User,
      {
        $or: [
          { email: TEST_EMAIL },
          {
            providerUserId: {
              $in: ['fixed-fb-no-email', 'fixed-fb-no-email-2'],
            },
          },
        ],
      },
      { filters: { softDelete: false } },
    );
    for (const user of created) {
      await em.nativeDelete(NotificationSetting, { userId: user.id });
    }
    await em.nativeDelete(User, {
      $or: [
        { email: TEST_EMAIL },
        {
          providerUserId: { $in: ['fixed-fb-no-email', 'fixed-fb-no-email-2'] },
        },
      ],
    });
    await app.close();
  });

  it('happy path → 200 with the auth.md response envelope', async () => {
    verifierMock.verify.mockResolvedValueOnce({
      providerUserId: 'fixed-google-sub',
      email: TEST_EMAIL,
    });

    const res = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'google', id_token: 'fake-token', language: 'vi' })
      .expect(200);

    expect(res.body).toMatchObject({
      token_type: 'Bearer',
      expires_in: 3600,
      user: {
        is_new_user: true,
        // Brand-new user has no USER_PROFILE yet → onboarding not completed.
        has_completed_onboarding: false,
        language: 'vi',
      },
    });
    expect(typeof res.body.access_token).toBe('string');
    expect(res.body.access_token.length).toBeGreaterThan(0);
    expect(typeof res.body.user.user_id).toBe('string');

    // The signed token lifetime must match the advertised expires_in (3600s):
    // decode the JWT and assert exp - iat equals the advertised value.
    const [, payloadB64] = String(res.body.access_token).split('.');
    const payload = JSON.parse(
      Buffer.from(payloadB64, 'base64').toString('utf8'),
    ) as { iat: number; exp: number };
    expect(payload.exp - payload.iat).toBe(res.body.expires_in);
    expect(payload.exp - payload.iat).toBe(3600);
  });

  it('Facebook no-email path → 200 and repeat login returns the same user', async () => {
    verifierMock.verify.mockResolvedValueOnce({
      providerUserId: 'fixed-fb-no-email',
    });
    const first = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'facebook', id_token: 'fake-token', language: 'en' })
      .expect(200);

    expect(first.body.user.is_new_user).toBe(true);
    expect(first.body.user.language).toBe('en');
    const userId = first.body.user.user_id as string;

    const [, payloadB64] = String(first.body.access_token).split('.');
    const payload = JSON.parse(
      Buffer.from(payloadB64, 'base64').toString('utf8'),
    ) as { email: string | null };
    expect(payload.email).toBeNull();

    verifierMock.verify.mockResolvedValueOnce({
      providerUserId: 'fixed-fb-no-email',
    });
    const second = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'facebook', id_token: 'fake-token', language: 'en' })
      .expect(200);

    expect(second.body.user.user_id).toBe(userId);
    expect(second.body.user.is_new_user).toBe(false);

    verifierMock.verify.mockResolvedValueOnce({
      providerUserId: 'fixed-fb-no-email-2',
    });
    const other = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'facebook', id_token: 'fake-token', language: 'en' })
      .expect(200);

    expect(other.body.user.user_id).not.toBe(userId);
    expect(other.body.user.is_new_user).toBe(true);
  });

  it('invalid provider token → 401 { code: "AUTH-005" }', async () => {
    verifierMock.verify.mockRejectedValueOnce(
      new AppException('AUTH-005', 401),
    );

    const res = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'google', id_token: 'bad-token', language: 'vi' })
      .expect(401);

    expect(res.body).toMatchObject({ code: 'AUTH-005' });
  });

  it('invalid request body (bad provider) → 400', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'twitter', id_token: 'x', language: 'vi' })
      .expect(400);
  });

  it('soft-deleted user (within window) is UNDELETED on re-login, not duplicated', async () => {
    const email = `e2e-undelete-${Date.now()}@example.com`;
    try {
      // 1. Create the user via the real endpoint.
      verifierMock.verify.mockResolvedValueOnce({
        providerUserId: 'undelete-sub',
        email,
      });
      const first = await request(app.getHttpServer())
        .post('/api/v1/auth/social')
        .send({ provider: 'google', id_token: 'fake-token', language: 'vi' })
        .expect(200);
      const userId = first.body.user.user_id as string;
      expect(first.body.user.is_new_user).toBe(true);

      // 2. Soft-delete the user directly in the DB (set deletedAt = now).
      const em = orm.em.fork();
      await em.nativeUpdate(User, { id: userId }, { deletedAt: new Date() });

      // 3. Re-login with the same provider subject. The lookup MUST see the
      // soft-deleted row (filter disabled) and route it through the undelete
      // branch — returning the SAME user_id, is_new_user=false, no duplicate.
      verifierMock.verify.mockResolvedValueOnce({
        providerUserId: 'undelete-sub',
        email,
      });
      const second = await request(app.getHttpServer())
        .post('/api/v1/auth/social')
        .send({ provider: 'google', id_token: 'fake-token', language: 'vi' })
        .expect(200);

      expect(second.body.user.user_id).toBe(userId);
      expect(second.body.user.is_new_user).toBe(false);

      // 4. Exactly ONE user row for that email (no duplicate), and it is
      // undeleted (deletedAt cleared).
      const count = await em
        .fork()
        .count(User, { email }, { filters: { softDelete: false } });
      expect(count).toBe(1);
      const row = await em
        .fork()
        .findOneOrFail(User, { email }, { filters: { softDelete: false } });
      expect(row.deletedAt).toBeFalsy();
    } finally {
      const em = orm.em.fork();
      const users = await em.find(
        User,
        { email },
        { filters: { softDelete: false } },
      );
      for (const u of users) {
        await em.nativeDelete(NotificationSetting, { userId: u.id });
      }
      await em.nativeDelete(User, { email });
    }
  });
});
