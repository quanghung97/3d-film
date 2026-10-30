// @ts-nocheck
import { jest } from '@jest/globals';
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import { MikroORM } from '@mikro-orm/postgresql';
import request from 'supertest';
import { App } from 'supertest/types';

import { FirebaseService } from '@common/firebase/firebase.service';
import { JobDispatcher } from '@common/sqs/services';
import { SQS_CLIENT } from '@common/sqs/constants';
import { JYOTISH_CLIENT } from '@/modules/vedic/services/vedic-grpc-client.service';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import { ProviderCredentialService } from '@/modules/auth/services/provider-credential.service';

import { AppModule } from '../../../src/app.module';
import { configureApp } from '../../../src/app.setup';
import { SocialVerifierService } from '../../../src/modules/auth/services/social-verifier.service';
import { AppException } from '../../../src/common/exceptions';
import { User } from '../../../src/modules/users/entities/user.entity';
import { UserOAuthIdentity } from '../../../src/modules/users/entities/user-oauth-identity.entity';
import { NotificationSetting } from '../../../src/modules/users/entities/notification-setting.entity';

// Unique email per run so reruns against the real DB stay green.
const TEST_EMAIL = `e2e-auth-${Date.now()}@example.com`;

describe('Auth — POST /api/v1/auth/social (e2e)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  const verifierMock = { verify: jest.fn() };

  beforeAll(async () => {
    // This suite updates schemas and deletes fixture rows; require an isolated DB.
    if (
      !process.env.DATABASE_NAME?.startsWith('astara_notifications_planning_')
    ) {
      throw new Error(
        'Auth e2e requires a disposable astara_notifications_planning_ database.',
      );
    }
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      // No real provider network calls — return a fixed identity.
      .overrideProvider(SocialVerifierService)
      .useValue(verifierMock)
      .overrideProvider(ProviderCredentialService)
      .useValue({ exchange: jest.fn().mockResolvedValue(null) })
      .overrideProvider(FirebaseService)
      .useValue({
        messaging: jest.fn(() => {
          throw new Error('FCM is disabled in auth e2e');
        }),
      })
      .overrideProvider(JobDispatcher)
      .useValue({ dispatch: jest.fn().mockResolvedValue(undefined) })
      .overrideProvider(SQS_CLIENT)
      .useValue({
        send: jest.fn(() => {
          throw new Error('SQS is disabled in auth e2e');
        }),
      })
      .overrideProvider(JYOTISH_CLIENT)
      .useValue({})
      .overrideProvider(VedicRestClient)
      .useValue({})
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    // Ensure tables exist (idempotent). Social identity lives in
    // user_oauth_identities, not on User — the schema is sourced from the
    // entity metadata, no legacy column shim required.
    orm = app.get(MikroORM);
    await orm.schema.update();
    // Raw throttler table is migration-owned, outside the ORM schema metadata.
    // Match Migration20260825060558 for this fresh disposable database only.
    await orm.em
      .getConnection()
      .execute(
        'create table if not exists "throttle_hits" ("key" varchar(255) not null primary key, "expires_at" timestamptz not null, "count" int not null default 1)',
      );
  });

  beforeEach(async () => {
    // Reset the per-IP throttle window so the functional cases stay
    // deterministic across reruns. Counters moved from Redis to the app's
    // own PostgreSQL `throttle_hits` table (PgThrottlerStorage), so the old
    // ioredis cleanup here not only cleared the wrong store, it stopped the
    // whole suite from loading once ioredis left package.json.
    await orm.em.getConnection().execute('DELETE FROM throttle_hits');
  });

  afterAll(async () => {
    if (!orm) {
      await app?.close();
      return;
    }
    // Clean up rows created by these cases so reruns stay deterministic.
    // Social identity lives in user_oauth_identities, so resolve the fixed
    // subs to their USER ids via the identity table, then delete identities,
    // NOTIFICATION_SETTINGs, and USER rows.
    const em = orm.em.fork();
    const identities = await em.find(
      UserOAuthIdentity,
      {
        providerUserId: {
          $in: [
            'fixed-google-sub',
            'fixed-fb-no-email',
            'fixed-fb-no-email-2',
            'fixed-logout-sub',
          ],
        },
      },
      { filters: { softDelete: false } },
    );
    const userIds = identities.map((i) => i.userId);
    for (const id of userIds) {
      await em.nativeDelete(NotificationSetting, { userId: id });
      await em.nativeDelete(UserOAuthIdentity, { userId: id });
    }
    await em.nativeDelete(User, { id: { $in: userIds } });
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

    expect(res.body.data).toMatchObject({
      token_type: 'Bearer',
      expires_in: 3600,
      user: {
        is_new_user: true,
        // Brand-new user has no USER_PROFILE yet → onboarding not completed.
        has_completed_onboarding: false,
        language: 'vi',
      },
    });
    expect(typeof res.body.data.access_token).toBe('string');
    expect(res.body.data.access_token.length).toBeGreaterThan(0);
    expect(typeof res.body.data.user.user_id).toBe('string');

    // The signed token lifetime must match the advertised expires_in (3600s):
    // decode the JWT and assert exp - iat equals the advertised value.
    const [, payloadB64] = String(res.body.data.access_token).split('.');
    const payload = JSON.parse(
      Buffer.from(payloadB64, 'base64').toString('utf8'),
    ) as { iat: number; exp: number };
    expect(payload.exp - payload.iat).toBe(res.body.data.expires_in);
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

    expect(first.body.data.user.is_new_user).toBe(true);
    expect(first.body.data.user.language).toBe('en');
    const userId = first.body.data.user.user_id as string;
    const beforeLanguageChange = await orm.em
      .fork()
      .findOneOrFail(User, { id: userId });

    const [, payloadB64] = String(first.body.data.access_token).split('.');
    const payload = JSON.parse(
      Buffer.from(payloadB64, 'base64').toString('utf8'),
    ) as { email: string | null };
    expect(payload.email).toBeNull();

    verifierMock.verify.mockResolvedValueOnce({
      providerUserId: 'fixed-fb-no-email',
    });
    const second = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'facebook', id_token: 'fake-token', language: 'fr' })
      .expect(200);

    expect(second.body.data.user.user_id).toBe(userId);
    expect(second.body.data.user.is_new_user).toBe(false);

    expect(second.body.data.user.language).toBe('fr');
    const persisted = await orm.em.fork().findOneOrFail(User, { id: userId });
    expect(persisted.language).toBe('fr');
    expect(persisted.notificationPlanVersion).toBe(
      beforeLanguageChange.notificationPlanVersion + 1,
    );

    verifierMock.verify.mockResolvedValueOnce({
      providerUserId: 'fixed-fb-no-email-2',
    });
    const other = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'facebook', id_token: 'fake-token', language: 'en' })
      .expect(200);

    expect(other.body.data.user.user_id).not.toBe(userId);
    expect(other.body.data.user.is_new_user).toBe(true);
  });

  it('invalid provider token → 401 { code: "AUTH-005" }', async () => {
    verifierMock.verify.mockRejectedValueOnce(
      new AppException('AUTH-005', 401),
    );

    const res = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'google', id_token: 'bad-token', language: 'vi' })
      .expect(401);

    expect(res.body.error).toMatchObject({ code: 'AUTH-005' });
  });

  it('invalid request body (bad provider) → 400', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'twitter', id_token: 'x', language: 'vi' })
      .expect(400);
  });

  it('authenticated logout → 200', async () => {
    verifierMock.verify.mockResolvedValueOnce({
      providerUserId: 'fixed-logout-sub',
      email: `e2e-logout-${Date.now()}@example.com`,
    });
    const login = await request(app.getHttpServer())
      .post('/api/v1/auth/social')
      .send({ provider: 'google', id_token: 'fake-token', language: 'en' })
      .expect(200);

    await request(app.getHttpServer())
      .post('/api/v1/auth/logout')
      .set('Authorization', `Bearer ${login.body.data.access_token}`)
      .expect(200)
      .expect({ success: true, message: 'OK', data: null });
  });

  it('logout without an access token → 401', async () => {
    await request(app.getHttpServer()).post('/api/v1/auth/logout').expect(401);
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
      const userId = first.body.data.user.user_id as string;
      expect(first.body.data.user.is_new_user).toBe(true);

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

      expect(second.body.data.user.user_id).toBe(userId);
      expect(second.body.data.user.is_new_user).toBe(false);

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
