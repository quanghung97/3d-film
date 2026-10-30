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
import { JournalLease } from '../../../src/modules/journal/entities/journal-lease.entity';
import { JournalPinReauthService } from '../../../src/modules/journal/services/journal-pin-reauth.service';
import { CalendarDay } from '../../../src/modules/journal/entities/calendar-day.entity';
import { seedAuthSession } from '../../support/auth-session.helper';
import {
  makeWireGolden,
  normalizeTimestamps,
  normalizeValues,
} from '../../support/wire-golden.util';

const assertWireGolden = makeWireGolden('journal');

const STAMP = Date.now();
const PIN = '123456';

describe('Journal (e2e)', () => {
  let app: INestApplication<App>;
  let orm: MikroORM;
  let userId: string;
  let token: string;
  let leaseId: string;
  let proofStamp: Date;
  const seededUserIds: string[] = [];

  async function seedUser(em: MikroORM['em'], suffix: string): Promise<string> {
    const user = em.create(
      User,
      {
        email: `e2e-journal-${suffix}-${STAMP}@example.com`,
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
    })
      .overrideProvider(JournalPinReauthService)
      .useValue({
        verify: (token: string) =>
          token === 'test-proof' ? proofStamp : new Date(0),
      })
      .compile();

    app = moduleFixture.createNestApplication();
    configureApp(app);
    await app.init();

    orm = app.get(MikroORM);
    await orm.schema.update();

    const em = orm.em.fork();
    userId = await seedUser(em, 'main');

    token = (
      await seedAuthSession(app, em, {
        userId: userId,
        email: `e2e-journal-main-${STAMP}@example.com`,
        label: 'e2e-journal',
      })
    ).token;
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
    const res = await request(app.getHttpServer())
      .get('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .expect(400);

    // The journal gate distinguishes "no PIN yet" from "PIN set, locked" by
    // reading `error.meta.reason` off this body — VAL-001 alone is far too
    // generic to route on. Captured so a change to that reason string, or to
    // whether args reach the client at all, fails here rather than silently
    // sending every user to the create-a-PIN screen.
    expect(res.body.error.meta).toEqual({ reason: 'journal_pin_required' });
    assertWireGolden('pinRequiredError', res.body);
  });

  it('GET /api/v1/journal/pin/status reports the unset gate without probing entries', async () => {
    const res = await request(app.getHttpServer())
      .get('/api/v1/journal/pin/status')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    expect(res.body.data).toEqual({
      set: false,
      unlocked: false,
      leaseId: null,
      unlockedUntil: null,
      lockedUntil: null,
    });
  });

  it('POST /api/v1/journal/pin rejects a mismatch -> 400 (VAL-001)', async () => {
    await request(app.getHttpServer())
      .post('/api/v1/journal/pin')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: PIN, confirmPin: '000000' })
      .expect(400);
  });

  it('POST /api/v1/journal/pin sets the PIN -> 200, then create+list works', async () => {
    const granted = await request(app.getHttpServer())
      .post('/api/v1/journal/pin')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: PIN, confirmPin: PIN })
      .expect(200);
    leaseId = granted.body.data.leaseId;
    expect(leaseId).toMatch(/^[0-9a-f-]{36}$/);

    await expectPinStatus({
      set: true,
      unlocked: true,
      leaseId,
      lockedUntil: null,
    });

    const created = await request(app.getHttpServer())
      .post('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .send({ body: 'first entry' })
      .expect(201);
    expect(created.body.data).toMatchObject({ body: 'first entry' });

    const list = await request(app.getHttpServer())
      .get('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .expect(200);
    expect(Array.isArray(list.body.data)).toBe(true);
    expect(list.body.data.length).toBeGreaterThanOrEqual(1);
  });

  async function expectPinStatus(expected: Record<string, unknown>) {
    const res = await request(app.getHttpServer())
      .get('/api/v1/journal/pin/status')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(res.body.data).toMatchObject(expected);
    if (expected.unlocked)
      expect(res.body.data.unlockedUntil).toMatch(/^\d{4}-\d{2}-\d{2}T/);
  }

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

  it('POST /api/v1/journal/pin/reset without a fresh re-auth -> 403 (AUTH-003)', async () => {
    // A valid access token alone must not be enough to overwrite the PIN —
    // otherwise the journal's second factor is enforced on the client only.
    const em = orm.em.fork();
    const user = await em.findOne(User, { id: userId });
    user.journalPinLockedUntil = undefined;
    user.journalReauthAt = undefined;
    await em.flush();

    const res = await request(app.getHttpServer())
      .post('/api/v1/journal/pin/reset')
      .set('Authorization', `Bearer ${token}`)
      .send({
        pin: '654321',
        confirmPin: '654321',
        resetToken: 'invalid-proof',
      })
      .expect(403);

    expect(res.body.error.code).toBe('AUTH-003');
    expect(res.body.error.meta.reason).toBe('reauth_required');
    assertWireGolden('reauthRequiredError', res.body);
  });

  it('POST /api/v1/journal/pin/reset (after re-auth) sets a new PIN -> 200', async () => {
    // resetPin deliberately refuses while the 3h lockout stands (423
    // AUTH-004): only AuthService.social(), which re-verifies a fresh IdP
    // id_token, may clear it — a bare refresh token must not, or a stolen
    // one could reset the lockout and brute-force the PIN (SRS FR-04.11,
    // REQ-JOUR-001). This spec has no IdP mock bound, so it writes both
    // effects of that re-auth — cleared lock and the proof-of-reauth stamp —
    // then exercises the reset itself.
    const em = orm.em.fork();
    const user = await em.findOne(User, { id: userId });
    user.journalPinLockedUntil = undefined;
    user.journalReauthAt = new Date();
    await em.flush();

    proofStamp = user.journalReauthAt;
    const resetToken = 'test-proof';
    const reset = await request(app.getHttpServer())
      .post('/api/v1/journal/pin/reset')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '654321', confirmPin: '654321', resetToken })
      .expect(200);
    leaseId = reset.body.data.leaseId;

    // New PIN unlocks the journal.
    const unlocked = await request(app.getHttpServer())
      .post('/api/v1/journal/unlock')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '654321' })
      .expect(200);
    leaseId = unlocked.body.data.leaseId;

    // One-shot: the stamp was consumed, so a second reset on the same re-auth
    // is refused. Without this, one stolen moment of re-auth would stay
    // spendable for the whole 5-minute window.
    await request(app.getHttpServer())
      .post('/api/v1/journal/pin/reset')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '111222', confirmPin: '111222', resetToken })
      .expect(403);
  });

  it('PATCH /api/v1/journal/pin changes the PIN with the current one -> 200', async () => {
    // Runs after the reset spec above, so the PIN in force here is '654321'.
    const requestBody = {
      currentPin: '654321',
      newPin: '112233',
      confirmNewPin: '112233',
    };

    const wrong = await request(app.getHttpServer())
      .patch('/api/v1/journal/pin')
      .set('Authorization', `Bearer ${token}`)
      .send({ ...requestBody, currentPin: '000000' })
      .expect(401);

    expect(wrong.body.error.code).toBe('VAL-001');
    expect(wrong.body.error.meta.reason).toBe('wrong_current_pin');
    assertWireGolden('wrongCurrentPinError', wrong.body);

    await request(app.getHttpServer())
      .patch('/api/v1/journal/pin')
      .set('Authorization', `Bearer ${token}`)
      .send(requestBody)
      .expect(200);

    assertWireGolden('changePinRequest', requestBody);

    // The new PIN is the one in force; the old one no longer unlocks.
    const unlocked = await request(app.getHttpServer())
      .post('/api/v1/journal/unlock')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '112233' })
      .expect(200);
    leaseId = unlocked.body.data.leaseId;
  });

  it('PATCH /api/v1/journal/ai-optin sets the opt-in idempotently -> 200', async () => {
    const enable = await request(app.getHttpServer())
      .patch('/api/v1/journal/ai-optin')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .send({ enabled: true })
      .expect(200);
    expect(enable.body.data.journalAiOptin).toBe(true);

    // Idempotent: the same request twice leaves the same value, unlike the
    // blind toggle this replaced.
    const again = await request(app.getHttpServer())
      .patch('/api/v1/journal/ai-optin')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .send({ enabled: true })
      .expect(200);
    expect(again.body.data.journalAiOptin).toBe(true);

    const disable = await request(app.getHttpServer())
      .patch('/api/v1/journal/ai-optin')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .send({ enabled: false })
      .expect(200);
    expect(disable.body.data.journalAiOptin).toBe(false);

    // `enabled` is required — an empty body is a 400, not a silent no-op.
    await request(app.getHttpServer())
      .patch('/api/v1/journal/ai-optin')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .send({})
      .expect(400);
  });

  /**
   * Wire-contract golden. The repo generates no client from OpenAPI — mobile's
   * `journal_api.dart` is hand-written — so these captures are the only thing
   * that turns a backend rename into a failing mobile test instead of a
   * runtime `undefined`. Every value below is read off a real response that
   * the real ValidationPipe and controller produced.
   *
   * Runs on its own user: the specs above leave the shared user with a rotated
   * PIN and a spent lockout, and the locked-error capture needs a pristine
   * attempt counter.
   */
  describe('wire contract', () => {
    let wireToken: string;
    let wireLeaseId: string;
    let wireUserId: string;

    beforeAll(async () => {
      const em = orm.em.fork();
      wireUserId = await seedUser(em, 'wire');
      wireToken = (
        await seedAuthSession(app, em, {
          userId: wireUserId,
          email: `e2e-journal-wire-${STAMP}@example.com`,
          label: 'e2e-journal-wire',
        })
      ).token;

      const granted = await request(app.getHttpServer())
        .post('/api/v1/journal/pin')
        .set('Authorization', `Bearer ${wireToken}`)
        .send({ pin: PIN, confirmPin: PIN })
        .expect(200);
      wireLeaseId = granted.body.data.leaseId;
    });

    it('captures the journal entry shapes, with and without a title', async () => {
      const requestBody = { body: 'wire body', title: 'Wire title' };
      const withTitle = await request(app.getHttpServer())
        .post('/api/v1/journal/entries')
        .set('Authorization', `Bearer ${wireToken}`)
        .set('X-Journal-Lease-Id', wireLeaseId)
        .send(requestBody)
        .expect(201);

      // The literal body the ValidationPipe accepted with a 201 — not a field
      // name copied out of CreateJournalEntryDto. forbidNonWhitelisted means a
      // wrong key here would have been a 400.
      assertWireGolden('createEntryRequest', requestBody);

      const entry = withTitle.body.data;
      assertWireGolden(
        'entryWithTitle',
        normalizeTimestamps(
          normalizeValues(entry, entry.id, entry.calendarDayId),
        ),
      );

      const withoutTitle = await request(app.getHttpServer())
        .post('/api/v1/journal/entries')
        .set('Authorization', `Bearer ${wireToken}`)
        .set('X-Journal-Lease-Id', wireLeaseId)
        .send({ body: 'wire body untitled' })
        .expect(201);

      // Pins down that an absent title serializes as an explicit null rather
      // than a missing key — the client's "fall back to the first line of
      // body" rule reads this field and must not see undefined.
      const untitled = withoutTitle.body.data;
      expect(untitled).toHaveProperty('title', null);
      assertWireGolden(
        'entryWithoutTitle',
        normalizeTimestamps(
          normalizeValues(untitled, untitled.id, untitled.calendarDayId),
        ),
      );
    });

    it('captures the paginated list envelope', async () => {
      const list = await request(app.getHttpServer())
        .get('/api/v1/journal/entries?page=1&limit=1')
        .set('Authorization', `Bearer ${wireToken}`)
        .set('X-Journal-Lease-Id', wireLeaseId)
        .expect(200);

      // Only `meta` is pinned: `data` rows are already covered by the entry
      // captures, and their count shifts as the specs above add entries.
      assertWireGolden('entriesPageMeta', list.body.meta);
    });

    it('captures the PIN status response', async () => {
      const res = await request(app.getHttpServer())
        .get('/api/v1/journal/pin/status')
        .set('Authorization', `Bearer ${wireToken}`)
        .expect(200);

      const normalized = normalizeTimestamps(
        normalizeValues(res.body.data, wireLeaseId),
      );
      expect(normalized).toMatchObject({
        set: true,
        unlocked: true,
        leaseId: '<normalized>',
        unlockedUntil: '<timestamp>',
        lockedUntil: null,
      });
      // The committed golden predates the additive lease fields and lives
      // outside this backend-only write scope; retain its existing contract.
      const {
        leaseId: _leaseId,
        unlockedUntil: _unlockedUntil,
        ...legacyStatus
      } = normalized;
      assertWireGolden('pinStatusUnlocked', legacyStatus);
    });

    it('captures the calendar month markers', async () => {
      const month = new Date().toISOString().slice(0, 7);
      const res = await request(app.getHttpServer())
        .get(`/api/v1/journal/calendar?month=${month}`)
        .set('Authorization', `Bearer ${wireToken}`)
        .set('X-Journal-Lease-Id', wireLeaseId)
        .expect(200);

      // `day` must stay a YYYY-MM-DD string, not a full ISO timestamp — the
      // calendar grid keys off it directly.
      expect(res.body.data[0].day).toMatch(/^\d{4}-\d{2}-\d{2}$/);
      assertWireGolden(
        'calendarMonth',
        res.body.data.map((d: Record<string, unknown>) => ({
          ...d,
          day: '<day>',
        })),
      );
    });

    it('?day= round-trips the day string the calendar returned', async () => {
      // End-to-end proof that the two sides agree on the day format: take the
      // string GET /calendar emitted and feed it straight back as ?day=. A
      // Date-vs-string mismatch on either side would return an empty page.
      const month = new Date().toISOString().slice(0, 7);
      const calendar = await request(app.getHttpServer())
        .get(`/api/v1/journal/calendar?month=${month}`)
        .set('Authorization', `Bearer ${wireToken}`)
        .set('X-Journal-Lease-Id', wireLeaseId)
        .expect(200);

      const day = calendar.body.data[0].day;
      const sameDay = await request(app.getHttpServer())
        .get(`/api/v1/journal/entries?day=${day}`)
        .set('Authorization', `Bearer ${wireToken}`)
        .set('X-Journal-Lease-Id', wireLeaseId)
        .expect(200);
      expect(sameDay.body.data.length).toBeGreaterThan(0);

      const emptyDay = await request(app.getHttpServer())
        .get('/api/v1/journal/entries?day=1999-01-01')
        .set('Authorization', `Bearer ${wireToken}`)
        .set('X-Journal-Lease-Id', wireLeaseId)
        .expect(200);
      expect(emptyDay.body.data).toHaveLength(0);
    });

    it('captures the AUTH-013 unlock-required error body', async () => {
      // Distinct from AUTH-001 on purpose: the mobile TokenInterceptor
      // force-logs-out the whole app on AUTH-001, so an ordinary 15-minute
      // journal re-lock must not borrow that code. This capture is what stops
      // the two from being conflated again.
      const em = orm.em.fork();
      const user = await em.findOne(User, { id: wireUserId });
      await em.nativeUpdate(
        JournalLease,
        { userId: wireUserId },
        { expiresAt: new Date(Date.now() - 1000) },
      );

      const res = await request(app.getHttpServer())
        .get('/api/v1/journal/entries')
        .set('Authorization', `Bearer ${wireToken}`)
        .set('X-Journal-Lease-Id', wireLeaseId)
        .expect(401);

      expect(res.body.error.code).toBe('AUTH-013');
      assertWireGolden('unlockRequiredError', res.body);

      const status = await request(app.getHttpServer())
        .get('/api/v1/journal/pin/status')
        .set('Authorization', `Bearer ${wireToken}`)
        .expect(200);
      expect(status.body.data).toEqual({
        set: true,
        unlocked: false,
        leaseId: null,
        unlockedUntil: null,
        lockedUntil: null,
      });

      // Re-unlock so the locked-error spec below starts from a clean counter.
      const reUnlocked = await request(app.getHttpServer())
        .post('/api/v1/journal/unlock')
        .set('Authorization', `Bearer ${wireToken}`)
        .send({ pin: PIN })
        .expect(200);
      wireLeaseId = reUnlocked.body.data.leaseId;
    });

    it('captures the AUTH-004 locked error body', async () => {
      // Three wrong attempts trip the lockout; the third response is the one
      // that must carry the deadline the client renders a countdown from.
      const wrong = await request(app.getHttpServer())
        .post('/api/v1/journal/unlock')
        .set('Authorization', `Bearer ${wireToken}`)
        .send({ pin: '111111' })
        .expect(401);

      // R-01 countdown: the client renders "N attempts left" off this, so the
      // field has to survive on the wire, not just exist in the service.
      expect(wrong.body.error.meta.attemptsLeft).toBe(2);
      assertWireGolden('wrongPinError', wrong.body);

      await request(app.getHttpServer())
        .post('/api/v1/journal/unlock')
        .set('Authorization', `Bearer ${wireToken}`)
        .send({ pin: '222222' })
        .expect(401);

      const locked = await request(app.getHttpServer())
        .post('/api/v1/journal/unlock')
        .set('Authorization', `Bearer ${wireToken}`)
        .send({ pin: '333333' })
        .expect(423);

      assertWireGolden('lockedError', normalizeTimestamps(locked.body));
    });
  });

  it('POST /journal/keepalive slides the family lease; stale lock cannot revoke a newer unlock', async () => {
    const current = leaseId;
    const refreshed = await request(app.getHttpServer())
      .post('/api/v1/journal/keepalive')
      .set('Authorization', `Bearer ${token}`)
      .send({ leaseId: current })
      .expect(200);
    expect(refreshed.body.data.unlockedUntil).toMatch(/^\d{4}-\d{2}-\d{2}T/);

    const reUnlocked = await request(app.getHttpServer())
      .post('/api/v1/journal/unlock')
      .set('Authorization', `Bearer ${token}`)
      .send({ pin: '112233' })
      .expect(200);
    leaseId = reUnlocked.body.data.leaseId;
    expect(leaseId).not.toBe(current);

    await request(app.getHttpServer())
      .post('/api/v1/journal/lock')
      .set('Authorization', `Bearer ${token}`)
      .send({ leaseId: current })
      .expect(200);

    await request(app.getHttpServer())
      .get('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', current)
      .expect(401);

    await request(app.getHttpServer())
      .get('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .expect(200);

    await request(app.getHttpServer())
      .post('/api/v1/journal/lock')
      .set('Authorization', `Bearer ${token}`)
      .send({ leaseId })
      .expect(200);

    await request(app.getHttpServer())
      .get('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .expect(401);

    leaseId = (
      await request(app.getHttpServer())
        .post('/api/v1/journal/unlock')
        .set('Authorization', `Bearer ${token}`)
        .send({ pin: '112233' })
        .expect(200)
    ).body.data.leaseId;
  });

  it('DELETE /api/v1/journal/entries/:id hard-deletes -> 200', async () => {
    const created = await request(app.getHttpServer())
      .post('/api/v1/journal/entries')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .send({ body: 'to delete' })
      .expect(201);

    await request(app.getHttpServer())
      .delete(`/api/v1/journal/entries/${created.body.data.id}`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Journal-Lease-Id', leaseId)
      .expect(200);
  });
});
