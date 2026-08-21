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
import { JournalEntry } from '../../../src/modules/journal/entities/journal-entry.entity';
import { CalendarDay } from '../../../src/modules/journal/entities/calendar-day.entity';

const STAMP = Date.now();
const PIN = '123456';

describe('Journal (e2e)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let userId: string;
  let token: string;
  const seededUserIds: string[] = [];

  async function seedUser(em: MikroORM['em'], suffix: string): Promise<string> {
    const user = em.create(
      User,
      {
        email: `e2e-journal-${suffix}-${STAMP}@example.com`,
        authProvider: 'google',
        providerUserId: `google-journal-${suffix}-${STAMP}`,
        language: 'en',
        timezone: 'Asia/Ho_Chi_Minh',
      },
      { partial: true },
    );
    em.persist(user);
    await em.flush();
    seededUserIds.push(user.id);
    return user.id;
  }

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
    userId = await seedUser(em, 'main');

    const tokenService = app.get(TokenService);
    token = tokenService.generateToken({
      sub: userId,
      email: `e2e-journal-main-${STAMP}@example.com`,
      type: 'employee',
      is_premium: false,
      trial_ends_at: null,
    });
  });

  afterAll(async () => {
    const em = orm.em.fork();
    await em.nativeDelete(JournalEntry, { userId: { $in: seededUserIds } });
    await em.nativeDelete(CalendarDay, { userId: { $in: seededUserIds } });
    await em.nativeDelete(User, { id: { $in: seededUserIds } });
    await app.close();
  });

  it('POST /api/v1/journal/pin without JWT -> 401', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/journal/pin')
      .send({ pin: PIN, confirmPin: PIN })
      .expect(401);
  });

  it('GET /api/v1/journal/entries is gated until a PIN is set -> 400 (VAL-001)', async () => {
    await request(app.getHttpServer())
      .get('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .expect(400);
  });

  it('POST /api/v1/journal/pin rejects a mismatch -> 400 (VAL-001)', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/journal/pin')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: PIN, confirmPin: '000000' })
      .expect(400);
  });

  it('POST /api/v1/journal/pin sets the PIN -> 200, then create+list works', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/journal/pin')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: PIN, confirmPin: PIN })
      .expect(200);

    const created = await request(app.getHttpServer())
      .post('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .send({ body: 'first entry' })
      .expect(201);
    expect(created.body).toMatchObject({ body: 'first entry' });

    const list = await request(app.getHttpServer())
      .get('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(Array.isArray(list.body.data)).toBe(true);
    expect(list.body.data.length).toBeGreaterThanOrEqual(1);
  });

  it('POST /api/v1/journal/unlock locks after 3 wrong attempts -> 423, and stays locked', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/journal/unlock')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '111111' })
      .expect(401);
    await request(app.getHttpServer())
      .post('/api/v1/journal/unlock')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '222222' })
      .expect(401);
    await request(app.getHttpServer())
      .post('/api/v1/journal/unlock')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '333333' })
      .expect(423);
    // Correct PIN within the window is still locked.
    await request(app.getHttpServer())
      .post('/api/v1/journal/unlock')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: PIN })
      .expect(423);
  });

  it('POST /api/v1/journal/pin/reset (re-auth) clears the lock and sets a new PIN -> 200', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/journal/pin/reset')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '654321', confirmPin: '654321' })
      .expect(200);

    // New PIN unlocks the journal.
    await request(app.getHttpServer())
      .post('/api/v1/journal/unlock')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '654321' })
      .expect(200);
  });

  it('PATCH /api/v1/journal/ai-optin flips the opt-in -> 200', async () => {
    const res = await request(app.getHttpServer())
      .patch('/api/v1/journal/ai-optin')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(res.body).toHaveProperty('journalAiOptin');
    expect(typeof res.body.journalAiOptin).toBe('boolean');
  });

  it('DELETE /api/v1/journal/entries/:id hard-deletes -> 200', async () => {
    const created = await request(app.getHttpServer())
      .post('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .send({ body: 'to delete' })
      .expect(201);

    await request(app.getHttpServer())
      .delete(`/api/v1/journal/entries/${created.body.id}`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
  });
});
