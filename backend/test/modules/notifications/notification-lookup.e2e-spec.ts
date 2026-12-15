// @ts-nocheck
import { Test } from '@nestjs/testing';
import { ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PassportModule } from '@nestjs/passport';
import { EntityManager } from '@mikro-orm/postgresql';
import { I18nContext, I18nService } from 'nestjs-i18n';
import { getLoggerToken } from 'nestjs-pino';
import { sign } from 'jsonwebtoken';
import request from 'supertest';

import { JwtAuthGuard } from '@common/security/guards/jwt-auth.guard';
import { JwtStrategy } from '@common/security/strategies/jwt.strategy';
import { JobDispatcher } from '@common/sqs/services';
import { NotificationsController } from '@/modules/notifications/controllers/notifications.controller';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { NotificationPreferenceService } from '@/modules/notifications/services/notification-preference.service';
import { Notification } from '@/modules/notifications/entities/notification.entity';

describe('Authenticated notification lookup (HTTP)', () => {
  const secret = 'notification-lookup-local-test-secret-32-characters';
  const id = '00000000-0000-4000-8000-000000000001';
  const foreignId = '00000000-0000-4000-8000-000000000002';
  const pendingId = '00000000-0000-4000-8000-000000000003';
  let app;
  let token;
  let em;
  let rows;

  beforeAll(async () => {
    rows = [
      {
        id,
        userId: 'u1',
        status: 'sent',
        type: 'ask-answered',
        title: 't',
        body: 'b',
        readAt: null,
        createdAt: new Date(),
        data: {
          titleKey: 'notifications.ask-answered.title',
          bodyKey: 'notifications.ask-answered.body',
          args: {},
          action: { version: 1, type: 'letters', conversationId: 'c1' },
          delivery: { context: { timezone: 'UTC' } },
        },
      },
      {
        id: foreignId,
        userId: 'u2',
        status: 'sent',
        title: 'private',
        body: 'private',
      },
      {
        id: pendingId,
        userId: 'u1',
        status: 'pending',
        title: 'future',
        body: 'future',
      },
    ];
    em = {
      getConnection: () => ({
        execute: async () => [{ deletion_state: 'active', language: 'vi' }],
      }),
      findOne: jest.fn(async (entity, where) =>
        entity === Notification
          ? (rows.find(
              (row) =>
                row.id === where.id &&
                row.userId === where.userId &&
                row.status === where.status,
            ) ?? null)
          : null,
      ),
      count: async () => 1,
      flush: jest.fn(),
    };
    const moduleRef = await Test.createTestingModule({
      imports: [PassportModule.register({ defaultStrategy: 'jwt' })],
      controllers: [NotificationsController],
      providers: [
        NotificationService,
        JwtAuthGuard,
        JwtStrategy,
        { provide: ConfigService, useValue: { get: () => secret } },
        {
          provide: 'APP_CONFIG',
          useValue: { accountDeletion: { sessionEnforcementEnabled: false } },
        },
        { provide: EntityManager, useValue: em },
        { provide: JobDispatcher, useValue: { dispatch: jest.fn() } },
        {
          provide: I18nService,
          useValue: { translate: (key, options) => `${options.lang}:${key}` },
        },
        {
          provide: getLoggerToken(NotificationService.name),
          useValue: { error: jest.fn() },
        },
        { provide: DeviceTokenService, useValue: {} },
        {
          provide: NotificationPreferenceService,
          useValue: {
            get: async () => ({ push_notifications_enabled: false }),
          },
        },
      ],
    }).compile();
    app = moduleRef.createNestApplication();
    const i18n = moduleRef.get(I18nService);
    app.use((_request, _response, next) =>
      I18nContext.create(new I18nContext('en', i18n), next),
    );
    app.useGlobalPipes(
      new ValidationPipe({
        whitelist: true,
        forbidNonWhitelisted: true,
        transform: true,
      }),
    );
    await app.init();
    token = sign({ sub: 'u1', language: 'vi' }, secret, { expiresIn: '1h' });
  });

  afterAll(async () => app?.close());
  beforeEach(() => jest.clearAllMocks());

  it('fetches a localized owner action without marking the notification read', async () => {
    const response = await request(app.getHttpServer())
      .get(`/notifications/${id}`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(response.body.title).toBe('vi:notifications.ask-answered.title');
    expect(response.body.data).toEqual({
      action: { version: 1, type: 'letters', conversationId: 'c1' },
    });
    expect(response.body).not.toHaveProperty('userId');
    expect(response.body.read_at).toBeNull();
    expect(rows[0].readAt).toBeNull();
    expect(em.flush).not.toHaveBeenCalled();
  });

  it.each([foreignId, pendingId])(
    'hides unavailable owner actions for %s',
    async (notificationId) => {
      await request(app.getHttpServer())
        .get(`/notifications/${notificationId}`)
        .set('Authorization', `Bearer ${token}`)
        .expect(404);
    },
  );

  it('rejects invalid UUID input before reaching the service query', async () => {
    await request(app.getHttpServer())
      .get('/notifications/not-a-uuid')
      .set('Authorization', `Bearer ${token}`)
      .expect(400);
    expect(em.findOne).not.toHaveBeenCalled();
  });

  it.each([undefined, 'invalid-token'])(
    'requires a valid signed JWT (%s)',
    async (bearer) => {
      const call = request(app.getHttpServer()).get(`/notifications/${id}`);
      if (bearer) call.set('Authorization', `Bearer ${bearer}`);
      await call.expect(401);
    },
  );

  it('keeps static preferences and badge routes ahead of the id lookup', async () => {
    const preference = await request(app.getHttpServer())
      .get('/notifications/preferences')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(preference.body.push_notifications_enabled).toBe(false);
    const badge = await request(app.getHttpServer())
      .get('/notifications/badge')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(badge.body.unread_count).toBe(1);
  });
});
