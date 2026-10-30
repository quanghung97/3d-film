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
import { Notification } from '../../../src/modules/notifications/entities/notification.entity';
import { DeviceToken } from '../../../src/modules/notifications/entities/device-token.entity';
import {
  DevicePlatform,
  NotificationStatus,
} from '../../../src/modules/notifications/enums';
import { NotificationType } from '../../../src/common/enums';
import { seedAuthSession } from '../../support/auth-session.helper';

const STAMP = Date.now();
const TEST_EMAIL = `e2e-notifications-${STAMP}@example.com`;
const OTHER_EMAIL = `e2e-notifications-other-${STAMP}@example.com`;

describe('Notifications (e2e)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let token: string;
  let userId: string;
  let otherUserId: string;

  // Seeded rows for cleanup
  let notifSent1Id: string;
  let notifSent2Id: string;
  let notifPendingId: string;
  let notifOtherUserId: string;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    const em = orm.em.fork();

    // Create primary test user
    const user = em.create(
      User,
      {
        email: TEST_EMAIL,
        language: 'en',
      },
      { partial: true },
    );
    // Create secondary user (for ownership test)
    const otherUser = em.create(
      User,
      {
        email: OTHER_EMAIL,
        language: 'en',
      },
      { partial: true },
    );
    em.persist(user);
    em.persist(otherUser);
    await em.flush();

    userId = user.id;
    otherUserId = otherUser.id;

    // Seed notifSent1 first (will have an earlier createdAt)
    const notifSent1 = em.create(
      Notification,
      {
        userId,
        type: NotificationType.AHA_MOMENT_READY,
        title: 'Sent 1',
        body: 'Body 1',
        status: NotificationStatus.SENT,
        sentAt: new Date('2024-01-01T10:00:00Z'),
      },
      { partial: true },
    );
    em.persist(notifSent1);
    await em.flush();

    // Small pause to guarantee a distinct createdAt for notifSent2
    await new Promise((r) => setTimeout(r, 5));

    const em2 = orm.em.fork();
    // Seed notifSent2 after notifSent1 so createdAt is strictly later
    const notifSent2 = em2.create(
      Notification,
      {
        userId,
        type: NotificationType.VEDIC_TIP,
        title: 'Sent 2',
        body: 'Body 2',
        status: NotificationStatus.SENT,
        sentAt: new Date('2024-01-02T10:00:00Z'),
      },
      { partial: true },
    );
    const notifPending = em2.create(
      Notification,
      {
        userId,
        type: NotificationType.AHA_MOMENT_READY,
        title: 'Pending',
        body: 'Body Pending',
        status: NotificationStatus.PENDING,
      },
      { partial: true },
    );
    // Notification owned by another user
    const notifOtherUser = em2.create(
      Notification,
      {
        userId: otherUserId,
        type: NotificationType.AHA_MOMENT_READY,
        title: 'Other user',
        body: 'Other body',
        status: NotificationStatus.SENT,
        sentAt: new Date('2024-01-01T10:00:00Z'),
      },
      { partial: true },
    );

    em2.persist(notifSent2);
    em2.persist(notifPending);
    em2.persist(notifOtherUser);
    await em2.flush();

    notifSent1Id = notifSent1.id;
    notifSent2Id = notifSent2.id;
    notifPendingId = notifPending.id;
    notifOtherUserId = notifOtherUser.id;

    token = (
      await seedAuthSession(app, em, {
        userId: userId,
        email: TEST_EMAIL,
        label: 'e2e-notif',
      })
    ).token;
  });

  afterAll(async () => {
    const em = orm.em.fork();
    await em.nativeDelete(DeviceToken, { userId });
    await em.nativeDelete(Notification, {
      id: {
        $in: [notifSent1Id, notifSent2Id, notifPendingId, notifOtherUserId],
      },
    });
    await em.nativeDelete(User, { id: { $in: [userId, otherUserId] } });
    await app.close();
  });

  // ── Device token routes ───────────────────────────────────────────────────

  it('POST /api/v1/notifications/device-tokens registers a token (201)', async () => {
    const res = await request(app.getHttpServer())
      .post('/api/v1/notifications/device-tokens')
      .set('Authorization', `Bearer ${token}`)
      .send({ token: 'test-fcm-token-abc', platform: DevicePlatform.ANDROID })
      .expect(201);

    // Minimal ack — body may be empty or contain a success indicator
    expect(res.status).toBe(201);
  });

  it('DELETE /api/v1/notifications/device-tokens removes a token (200)', async () => {
    // Re-register first to ensure it exists
    await request(app.getHttpServer())
      .post('/api/v1/notifications/device-tokens')
      .set('Authorization', `Bearer ${token}`)
      .send({ token: 'test-fcm-token-delete', platform: DevicePlatform.IOS })
      .expect(201);

    await request(app.getHttpServer())
      .delete('/api/v1/notifications/device-tokens')
      .set('Authorization', `Bearer ${token}`)
      .send({ token: 'test-fcm-token-delete' })
      .expect(200);
  });

  // ── In-app feed ───────────────────────────────────────────────────────────

  it('GET /api/v1/notifications returns only SENT notifications, newest first, paginated', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/notifications')
      .set('Authorization', `Bearer ${token}`)
      .query({ page: 1, limit: 10 })
      .expect(200);

    expect(res.body).toHaveProperty('data');
    expect(res.body).toHaveProperty('meta');

    const ids = res.body.data.map((n: { id: string }) => n.id);

    // SENT notifications must be present
    expect(ids).toContain(notifSent1Id);
    expect(ids).toContain(notifSent2Id);

    // PENDING must be absent
    expect(ids).not.toContain(notifPendingId);

    // Ordered newest first (notifSent2 created after notifSent1)
    const idx1 = ids.indexOf(notifSent2Id);
    const idx2 = ids.indexOf(notifSent1Id);
    expect(idx1).toBeLessThan(idx2);

    // NotificationDto shape — no status/user_id; has snake_case timestamps
    const item = res.body.data[0];
    expect(item).toHaveProperty('id');
    expect(item).toHaveProperty('type');
    expect(item).toHaveProperty('title');
    expect(item).toHaveProperty('body');
    expect(item).toHaveProperty('read_at');
    expect(item).toHaveProperty('sent_at');
    expect(item).toHaveProperty('created_at');
    expect(item).not.toHaveProperty('status');
    expect(item).not.toHaveProperty('user_id');
    expect(item).not.toHaveProperty('userId');
  });

  it('GET /api/v1/notifications/badge returns only the current user unread SENT count', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/notifications/badge')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body).toMatchObject({
      success: true,
      data: { unread_count: 2 },
    });
  });

  it('PATCH /api/v1/notifications/:id/read sets read_at (200)', async () => {
    await request(app.getHttpServer())
      .patch(`/api/v1/notifications/${notifSent1Id}/read`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    // Verify read_at was set in the DB
    const em = orm.em.fork();
    const n = await em.findOne(Notification, { id: notifSent1Id });
    expect(n?.readAt).not.toBeNull();
  });

  it("PATCH /api/v1/notifications/:id/read for another user's notification → 404", async () => {
    await request(app.getHttpServer())
      .patch(`/api/v1/notifications/${notifOtherUserId}/read`)
      .set('Authorization', `Bearer ${token}`)
      .expect(404);
  });

  it('GET /api/v1/notifications without JWT → 401', async () => {
    await request(app.getHttpServer()).get('/api/v1/notifications').expect(401);
  });
});
