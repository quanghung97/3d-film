// @ts-nocheck
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { APP_FILTER, APP_INTERCEPTOR } from '@nestjs/core';
import { EntityManager } from '@mikro-orm/postgresql';
import { I18nService } from 'nestjs-i18n';
import { sign } from 'jsonwebtoken';
import request from 'supertest';

import { configureApp } from '@/app.setup';
import { AllExceptionsFilter } from '@common/filters';
import { TransformInterceptor } from '@common/interceptors';
import { JwtStrategy } from '@common/security/strategies/jwt.strategy';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';
import { UserMeController } from '@/modules/users/controllers/user-me.controller';
import { UsersService } from '@/modules/users/services/users.service';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { mockPinoLoggers } from '../../config/logger-stub';
import errors from '../../../src/i18n/en/errors.json';

// Real controller, service, JWT strategy, validation and envelopes; only storage,
// entitlement and translation I/O are faked. No AppModule or database connection.
describe('User me timezone HTTP contract (no database)', () => {
  const userId = '11111111-1111-1111-1111-111111111111';
  const otherId = '22222222-2222-2222-2222-222222222222';
  const secret = 'user-me-contract-fixture-not-a-production-secret';
  let app;
  let users;
  let managed;
  let birth;
  let sessionActive;
  const em = {
    findOne: jest.fn(async (entity, where, options) => {
      if (entity === BirthData) return birth;
      if (entity !== User) return null;
      const row = users.get(where.id);
      if (
        !row ||
        (where.deletionState && where.deletionState !== row.deletionState)
      )
        return null;
      if (!managed.has(where.id) || options?.refresh) {
        managed.set(where.id, { ...row });
      }
      return managed.get(where.id);
    }),
    find: jest.fn(async () => []),
    nativeUpdate: jest.fn(async (_entity, where, data) => {
      const row = users.get(where.id);
      if (!row || row.deletionState !== where.deletionState) return 0;
      Object.assign(row, data);
      return 1;
    }),
    flush: jest.fn(),
    getConnection: () => ({
      execute: jest.fn(async (_sql, [sid]) => {
        const row = users.get(sid);
        return row
          ? [
              {
                revoked_at: sessionActive ? null : new Date(),
                expires_at: new Date(Date.now() + 60_000),
                deletion_state: row.deletionState,
              },
            ]
          : [];
      }),
    }),
  };
  const token = (id = userId, key = secret, expiresIn = '1h') =>
    sign({ sub: id, sid: id, type: 'user', language: 'en' }, key, {
      expiresIn,
    });

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [UserMeController],
      providers: [
        UsersService,
        JwtStrategy,
        {
          provide: ConfigService,
          useValue: {
            get: (key, fallback) =>
              ({
                NODE_ENV: 'development',
                JWT_SECRET: secret,
              })[key] ?? fallback,
          },
        },
        {
          provide: 'APP_CONFIG',
          useValue: { accountDeletion: { sessionEnforcementEnabled: true } },
        },
        { provide: EntityManager, useValue: em },
        {
          provide: ENTITLEMENT_READER,
          useValue: { isPremium: jest.fn(async () => false) },
        },
        {
          provide: I18nService,
          useValue: {
            translate: (key) => errors[key.replace('errors.', '')] ?? key,
          },
        },
        ...mockPinoLoggers('AllExceptionsFilter'),
        { provide: APP_FILTER, useClass: AllExceptionsFilter },
        { provide: APP_INTERCEPTOR, useClass: TransformInterceptor },
      ],
    }).compile();
    app = moduleRef.createNestApplication();
    configureApp(app);
    await app.init();
  });

  beforeEach(() => {
    jest.clearAllMocks();
    users = new Map(
      [userId, otherId].map((id) => [
        id,
        {
          id,
          timezone: 'UTC',
          language: 'en',
          name: 'Fixture profile',
          deletionState: 'active',
          onboardingCompleted: false,
          journalPinHash: 'private-pin-hash',
          journalAiOptin: false,
        },
      ]),
    );
    managed = new Map();
    birth = {
      birthDate: '1990-01-01',
      birthCity: 'Tokyo',
      timezone: 'Asia/Tokyo',
    };
    sessionActive = true;
  });

  afterAll(async () => {
    await app?.close();
  });

  it.each(['get', 'patch'])(
    '%s requires a valid JWT and retains the error envelope',
    async (method) => {
      for (const authorization of [
        undefined,
        'Bearer invalid',
        `Bearer ${token(userId, 'wrong-key')}`,
        `Bearer ${token(userId, secret, '-1s')}`,
      ]) {
        let req = request(app.getHttpServer())[method]('/api/v1/user/me');
        if (authorization) req = req.set('Authorization', authorization);
        const response = await req
          .send({ timezone: 'Asia/Ho_Chi_Minh' })
          .expect(401);
        expect(response.body).toEqual({
          success: false,
          message: expect.any(String),
          data: null,
          error: { code: 'AUTH-001', fields: {} },
        });
      }
      expect(em.findOne).not.toHaveBeenCalled();
      expect(em.nativeUpdate).not.toHaveBeenCalled();
    },
  );

  it.each(['deletion_pending', 'purging', 'revoked', 'missing'])(
    'rejects %s sessions before mutation',
    async (state) => {
      if (state === 'revoked') sessionActive = false;
      else if (state === 'missing') users.delete(userId);
      else users.get(userId).deletionState = state;
      const response = await request(app.getHttpServer())
        .patch('/api/v1/user/me')
        .set('Authorization', `Bearer ${token()}`)
        .send({ timezone: 'Asia/Ho_Chi_Minh' })
        .expect(401);
      expect(response.body.error.code).toBe('AUTH-009');
      expect(em.nativeUpdate).not.toHaveBeenCalled();
    },
  );

  it('GET is read-only and exposes device timezone separately from birth timezone', async () => {
    const response = await request(app.getHttpServer())
      .get('/api/v1/user/me')
      .set('Authorization', `Bearer ${token()}`)
      .expect(200);
    expect(response.body).toMatchObject({
      success: true,
      message: 'OK',
      data: {
        user_id: userId,
        timezone: 'UTC',
        birth_timezone: 'Asia/Tokyo',
      },
    });
    expect(response.body.data).not.toHaveProperty('journalPinHash');
    expect(em.nativeUpdate).not.toHaveBeenCalled();
    expect(em.flush).not.toHaveBeenCalled();
  });

  it('PATCH updates only its JWT owner and returns the fresh canonical envelope; repeat is a no-op', async () => {
    // Warm a stale identity-map entry, then prove PATCH does not return it.
    await request(app.getHttpServer())
      .get('/api/v1/user/me')
      .set('Authorization', `Bearer ${token()}`)
      .expect(200);
    const originalBirth = { ...birth };
    const response = await request(app.getHttpServer())
      .patch('/api/v1/user/me')
      .set('Authorization', `Bearer ${token()}`)
      .send({ timezone: 'Asia/Ho_Chi_Minh' })
      .expect(200);
    expect(response.body).toMatchObject({
      success: true,
      message: 'OK',
      data: {
        user_id: userId,
        timezone: 'Asia/Ho_Chi_Minh',
        birth_timezone: 'Asia/Tokyo',
        name: 'Fixture profile',
        next_required_checkpoint: 'profile',
      },
    });
    expect(response.body.data).not.toHaveProperty('journalPinHash');
    expect(em.nativeUpdate).toHaveBeenCalledWith(
      User,
      { id: userId, deletionState: 'active' },
      expect.objectContaining({
        timezone: 'Asia/Ho_Chi_Minh',
        notificationNextPlanAt: expect.any(Date),
        notificationPlanLeaseToken: null,
        notificationPlanLeaseUntil: null,
        notificationPlanStartedAt: null,
      }),
    );
    expect(users.get(otherId).timezone).toBe('UTC');
    expect(birth).toEqual(originalBirth);
    await request(app.getHttpServer())
      .patch('/api/v1/user/me')
      .set('Authorization', `Bearer ${token()}`)
      .send({ timezone: 'Asia/Ho_Chi_Minh' })
      .expect(200);
    const readBack = await request(app.getHttpServer())
      .get('/api/v1/user/me')
      .set('Authorization', `Bearer ${token()}`)
      .expect(200);
    expect(readBack.body.data.timezone).toBe('Asia/Ho_Chi_Minh');
    expect(em.nativeUpdate).toHaveBeenCalledTimes(1);
    expect(em.flush).not.toHaveBeenCalled();
  });

  it.each([
    'UTC',
    'Asia/Ho_Chi_Minh',
    'US/Eastern',
    'Etc/GMT+7',
    'Etc/GMT-7',
    'Asia/Kathmandu',
  ])('accepts named timezone %s', async (timezone) => {
    const response = await request(app.getHttpServer())
      .patch('/api/v1/user/me')
      .set('Authorization', `Bearer ${token()}`)
      .send({ timezone })
      .expect(200);
    expect(response.body.data.timezone).toBe(timezone);
  });

  it.each([
    {},
    { timezone: null },
    { timezone: '' },
    { timezone: '   ' },
    { timezone: 7 },
    { timezone: true },
    { timezone: [] },
    { timezone: {} },
    { timezone: 'Bad/Zone' },
    { timezone: 'A'.repeat(256) },
    ...['+07:00', '-07:00', '+0700', '-07', '+00:00'].map((timezone) => ({
      timezone,
    })),
    ...[
      'user_id',
      'userId',
      'name',
      'birth_timezone',
      'notification_settings',
    ].map((field) => ({ timezone: 'UTC', [field]: otherId })),
  ])(
    'rejects invalid or outside-contract input %j before storage reads/writes',
    async (body) => {
      const response = await request(app.getHttpServer())
        .patch('/api/v1/user/me')
        .set('Authorization', `Bearer ${token()}`)
        .send(body)
        .expect(400);
      expect(response.body).toEqual({
        success: false,
        message: expect.any(String),
        data: null,
        error: { code: 'VAL-001', fields: {} },
      });
      expect(em.findOne).not.toHaveBeenCalled();
      expect(em.nativeUpdate).not.toHaveBeenCalled();
      expect(em.flush).not.toHaveBeenCalled();
    },
  );

  it('Swagger documents JWT GET/PATCH, the required timezone-only request and additive response field', async () => {
    const { body: document } = await request(app.getHttpServer())
      .get('/api/v1/docs-json')
      .expect(200);
    const route = document.paths['/api/v1/user/me'];
    for (const method of ['get', 'patch']) {
      expect(route[method].security).toEqual(
        expect.arrayContaining([expect.any(Object)]),
      );
      expect(route[method].responses['401']).toBeDefined();
      expect(
        route[method].responses['200'].content['application/json'].schema
          .properties.data.properties,
      ).toMatchObject({
        timezone: { type: 'string' },
        birth_timezone: { type: 'string', nullable: true },
      });
    }
    expect(route.patch.responses['400']).toBeDefined();
    expect(route.patch.requestBody.required).toBe(true);
    const ref = route.patch.requestBody.content['application/json'].schema.$ref
      .split('/')
      .pop();
    const schema = document.components.schemas[ref];
    expect(Object.keys(schema.properties)).toEqual(['timezone']);
    expect(schema.required).toEqual(['timezone']);
    expect(schema.properties.timezone).toMatchObject({
      type: 'string',
      maxLength: 255,
      example: 'Asia/Ho_Chi_Minh',
    });
  });
});
