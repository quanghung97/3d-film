// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { randomUUID } from 'node:crypto';

import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { JournalService } from '@/modules/journal/services/journal.service';
import { JournalPinReauthService } from '@/modules/journal/services/journal-pin-reauth.service';
import { JournalLeaseService } from '@/modules/journal/services/journal-lease.service';
import {
  JOURNAL_PIN_LOCK_DURATION_MS,
  JOURNAL_REAUTH_WINDOW_MS,
} from '@/modules/journal/constants';
import { HashService } from '@common/security/services/hash.service';
import { AppException } from '@common/exceptions';
import { User } from '@/modules/users/entities/user.entity';
import { CalendarDay } from '@/modules/journal/entities/calendar-day.entity';
import { JournalEntry } from '@/modules/journal/entities/journal-entry.entity';

/**
 * In-memory fake EntityManager. `create` pushes into a per-entity store so
 * findOne/count/remove reflect the service's own writes (no real DB). HashService
 * is faked deterministically so set/unlock share the same "hash".
 */
function buildEm() {
  const state = {
    user: {
      id: 'user-uuid',
      timezone: 'UTC',
      journalPinHash: undefined as string | undefined,
      journalPinLockedUntil: undefined as Date | undefined,
      journalPinWrongAttempts: 0,
      journalReauthAt: undefined as Date | undefined,
      journalAiOptin: false,
    } as unknown as User,
    calendarDays: [] as Record<string, unknown>[],
    entries: [] as Record<string, unknown>[],
    leaseExpiresAt: undefined as Date | undefined,
  };

  const em = {
    findOne: jest.fn((entity: unknown, where: Record<string, unknown>) => {
      if (entity === User) {
        return Promise.resolve(
          (where.id as string) === state.user.id ? state.user : null,
        );
      }
      if (entity === CalendarDay) {
        if (where.id) {
          return Promise.resolve(
            state.calendarDays.find((c) => c.id === where.id) ?? null,
          );
        }
        return Promise.resolve(
          state.calendarDays.find(
            (c) =>
              c.userId === where.userId &&
              (c.day as Date).getTime() === (where.day as Date).getTime(),
          ) ?? null,
        );
      }
      if (entity === JournalEntry) {
        if (where.id) {
          return Promise.resolve(
            state.entries.find(
              (e) => e.id === where.id && e.userId === where.userId,
            ) ?? null,
          );
        }
      }
      return Promise.resolve(null);
    }),
    // getCalendarMonth() reads a whole month of CalendarDay rows; `day` arrives
    // as a {$gte,$lt} range so the fake honours those operators.
    find: jest.fn(
      (
        entity: unknown,
        where: Record<string, unknown>,
        options?: { orderBy?: Record<string, 'ASC' | 'DESC'> },
      ) => {
        if (entity !== CalendarDay) return Promise.resolve([]);
        const range = (where.day ?? {}) as { $gte?: Date; $lt?: Date };
        const rows = state.calendarDays.filter((c) => {
          if (c.userId !== where.userId) return false;
          if (
            where.hasJournal !== undefined &&
            c.hasJournal !== where.hasJournal
          ) {
            return false;
          }
          // The month query matches a day that carries EITHER marker, so the
          // fake has to honour `$or` — filtering on hasJournal alone would
          // hide exactly the event-only day these specs are about.
          const or = where.$or as Array<Record<string, unknown>> | undefined;
          if (
            or &&
            !or.some((clause) =>
              Object.entries(clause).every(([k, v]) => c[k] === v),
            )
          ) {
            return false;
          }
          const t = (c.day as Date).getTime();
          if (range.$gte && t < range.$gte.getTime()) return false;
          if (range.$lt && t >= range.$lt.getTime()) return false;
          return true;
        });

        // Honour orderBy rather than returning insertion order — otherwise a
        // service that dropped its orderBy would still pass an ordering test.
        const direction = options?.orderBy?.day;
        if (direction) {
          rows.sort((a, b) => {
            const delta = (a.day as Date).getTime() - (b.day as Date).getTime();
            return direction === 'DESC' ? -delta : delta;
          });
        }
        return Promise.resolve(rows);
      },
    ),
    findAndCount: jest.fn((entity: unknown, where: Record<string, unknown>) => {
      const rows =
        entity === JournalEntry
          ? state.entries.filter(
              (e) =>
                e.userId === where.userId &&
                // `?day=` narrows the list to one calendar day; absent means all.
                (where.calendarDayId === undefined ||
                  e.calendarDayId === where.calendarDayId),
            )
          : [];
      return Promise.resolve([rows, rows.length]);
    }),
    count: jest.fn((entity: unknown, where: Record<string, unknown>) => {
      if (entity === JournalEntry) {
        return Promise.resolve(
          state.entries.filter((e) => e.calendarDayId === where.calendarDayId)
            .length,
        );
      }
      return Promise.resolve(0);
    }),
    create: jest.fn((entity: unknown, data: Record<string, unknown>) => {
      const instance = {
        id: randomUUID(),
        createdAt: new Date(),
        updatedAt: new Date(),
        ...data,
      };
      if (entity === CalendarDay) {
        // Real MikroORM applies the schema's `default: false` for columns the
        // caller omits; this fake has to do the same, or an absent flag reads
        // as `undefined` where production would read `false`.
        state.calendarDays.push({
          hasEvent: false,
          hasAlert: false,
          ...instance,
        });
      } else if (entity === JournalEntry) {
        state.entries.push(instance);
      }
      return instance;
    }),
    persist: jest.fn(),
    remove: jest.fn((e: Record<string, unknown>) => {
      if (e && e.id) {
        state.entries = state.entries.filter((x) => x.id !== e.id);
      }
    }),
    flush: jest.fn(() => Promise.resolve()),
    nativeUpdate: jest.fn(
      (
        entity: unknown,
        where: Record<string, unknown>,
        values: Record<string, unknown>,
      ) => {
        if (
          entity !== User ||
          where.id !== state.user.id ||
          !state.user.journalReauthAt ||
          (where.journalReauthAt as Date)?.getTime() !==
            state.user.journalReauthAt.getTime() ||
          state.user.journalReauthAt.getTime() <
            Date.now() - JOURNAL_REAUTH_WINDOW_MS
        ) {
          return Promise.resolve(0);
        }
        Object.assign(state.user, values);
        return Promise.resolve(1);
      },
    ),
  } as Record<string, unknown>;

  // MED-17: createEntry/deleteEntry now wrap their writes in
  // `em.transactional(async (tx) => ...)` — the fake runs the callback
  // against this SAME em stub (no separate tx identity map needed for tests).
  em.transactional = jest.fn((cb: (tx: unknown) => unknown) => cb(em));

  return { em: em as unknown as EntityManager, state };
}

const pinReauth = { verify: jest.fn() };
const leaseService = {
  familyId: jest.fn(async () => 'family-id'),
  grantForFamily: jest.fn(async () => ({ leaseId: 'lease-id' })),
  status: jest.fn(async () => ({
    unlocked: true,
    leaseId: 'lease-id',
    unlockedUntil: new Date(Date.now() + 60_000).toISOString(),
  })),
  assertAndSlide: jest.fn(async (_userId, _sid, leaseId) => {
    if (leaseId !== 'lease-id') throw new AppException('AUTH-013', 401);
    return { unlockedUntil: new Date(Date.now() + 60_000).toISOString() };
  }),
};
const SID = 'session-id';
const LEASE = 'lease-id';

const hashService = {
  hashPassword: jest.fn((p: string) => Promise.resolve(`hash:${p}`)),
  comparePassword: jest.fn((p: string, hash?: string) =>
    Promise.resolve(hash === `hash:${p}`),
  ),
};

async function buildService(em: unknown) {
  const moduleRef = await Test.createTestingModule({
    providers: [
      JournalService,
      { provide: EntityManager, useValue: em },
      { provide: HashService, useValue: hashService },
      { provide: JournalPinReauthService, useValue: pinReauth },
      { provide: JournalLeaseService, useValue: leaseService },
    ],
  }).compile();
  return moduleRef.get(JournalService);
}

const PIN = '123456';

describe('JournalService', () => {
  let service: JournalService;
  let em: ReturnType<typeof buildEm>['em'];
  let state: ReturnType<typeof buildEm>['state'];

  beforeEach(async () => {
    jest.clearAllMocks();
    const built = buildEm();
    em = built.em;
    state = built.state;
    pinReauth.verify.mockImplementation(
      () => state.user.journalReauthAt ?? new Date(0),
    );
    service = await buildService(em);
    leaseService.grantForFamily.mockImplementation(async () => {
      state.leaseExpiresAt = new Date(Date.now() + 60 * 60 * 1000);
      return { leaseId: LEASE };
    });
    leaseService.status.mockImplementation(async () => {
      const unlocked =
        !!state.leaseExpiresAt && state.leaseExpiresAt.getTime() > Date.now();
      return {
        unlocked,
        leaseId: unlocked ? LEASE : null,
        unlockedUntil: unlocked ? state.leaseExpiresAt.toISOString() : null,
      };
    });
    leaseService.assertAndSlide.mockImplementation(
      async (_userId, _sid, leaseId) => {
        if (
          leaseId !== LEASE ||
          !state.leaseExpiresAt ||
          state.leaseExpiresAt.getTime() <= Date.now()
        )
          throw new AppException('AUTH-013', 401);
        state.leaseExpiresAt = new Date(Date.now() + 60 * 60 * 1000);
        return { unlockedUntil: state.leaseExpiresAt.toISOString() };
      },
    );
  });

  describe('set-pin-first-time', () => {
    it('stores the PIN hashed, never plaintext, and gates journal use until set', async () => {
      // Mandatory: no journal use before a PIN is set.
      await expect(
        service.createEntry('user-uuid', { body: 'hi' }, SID, LEASE),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });
      await expect(
        service.getEntries('user-uuid', { page: 1, limit: 20 }, SID, LEASE),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
      expect(state.user.journalPinHash).not.toBe(PIN);
      expect(em.flush).toHaveBeenCalled();
    });

    it('rejects a PIN/confirm mismatch with VAL-001', async () => {
      await expect(
        service.setPin('user-uuid', { pin: PIN, confirmPin: '000000' }, SID),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });
    });
  });

  describe('pin-status', () => {
    it('reports an account without a PIN as unset and locked-free', async () => {
      await expect(service.getPinStatus('user-uuid', SID)).resolves.toEqual({
        set: false,
        unlocked: false,
        leaseId: null,
        unlockedUntil: null,
        lockedUntil: null,
      });
    });

    it('reports the active unlock window without extending it', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      const before = state.leaseExpiresAt;

      await expect(service.getPinStatus('user-uuid', SID)).resolves.toEqual({
        set: true,
        unlocked: true,
        leaseId: LEASE,
        unlockedUntil: before.toISOString(),
        lockedUntil: null,
      });

      expect(state.leaseExpiresAt).toBe(before);
    });

    it('reports a set PIN that needs unlocking after the idle window', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      state.leaseExpiresAt = new Date(Date.now() - 1000);

      await expect(service.getPinStatus('user-uuid', SID)).resolves.toEqual({
        set: true,
        unlocked: false,
        leaseId: null,
        unlockedUntil: null,
        lockedUntil: null,
      });
    });

    it('reports the lockout deadline without allowing the PIN through', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      const lockedUntil = new Date(Date.now() + 60_000);
      state.user.journalPinLockedUntil = lockedUntil;

      const status = await service.getPinStatus('user-uuid', SID);

      expect(status.set).toBe(true);
      expect(status.unlocked).toBe(false);
      expect(status.lockedUntil).toBe(lockedUntil.toISOString());
    });
  });

  describe('unlock-success', () => {
    it('unlocks with the correct PIN and resets the attempt counter', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      // a prior wrong attempt must not block a later correct one
      await expect(
        service.unlock('user-uuid', { pin: '000000' }, SID),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 401 });

      const res = await service.unlock('user-uuid', { pin: PIN }, SID);
      expect(res).toEqual({ unlocked: true, leaseId: LEASE });
    });
  });

  describe('unlock-wrong-pin', () => {
    it('locks the journal (AUTH-004 / 423) on the 3rd consecutive wrong attempt, and stays locked', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      await expect(
        service.unlock('user-uuid', { pin: '111111' }, SID),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 401 });
      await expect(
        service.unlock('user-uuid', { pin: '222222' }, SID),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 401 });
      // 3rd wrong → lock
      await expect(
        service.unlock('user-uuid', { pin: '333333' }, SID),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });

      expect(state.user.journalPinLockedUntil).toBeInstanceOf(Date);
      expect(state.user.journalPinLockedUntil!.getTime()).toBeGreaterThan(
        Date.now(),
      );

      // Correct PIN within the window is still AUTH-004 (locked).
      await expect(
        service.unlock('user-uuid', { pin: PIN }, SID),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });
    });
  });

  /**
   * R-01: the user is told how many tries remain BEFORE the 3-hour lockout
   * lands. Without it the first warning they get is the lockout itself.
   */
  describe('unlock-wrong-pin-attempts-left', () => {
    it('counts down attemptsLeft, then omits it once locked', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      const first = await service
        .unlock('user-uuid', { pin: '111111' })
        .catch((e: AppException) => e);
      expect(first.code).toBe('VAL-001');
      expect(first.args?.attemptsLeft).toBe(2);

      const second = await service
        .unlock('user-uuid', { pin: '222222' })
        .catch((e: AppException) => e);
      expect(second.args?.attemptsLeft).toBe(1);

      // The third attempt IS the lockout: AUTH-004 carries the deadline
      // instead, and an `attemptsLeft: 0` would be a contradiction — there is
      // no attempt left to make.
      const third = await service
        .unlock('user-uuid', { pin: '333333' })
        .catch((e: AppException) => e);
      expect(third.code).toBe('AUTH-004');
      expect(third.args?.attemptsLeft).toBeUndefined();
      expect(third.args?.lockedUntil).toBeDefined();
    });

    it('reports the same countdown for a wrong current PIN on change', async () => {
      // changePin shares the budget, so it must share the countdown too —
      // otherwise the number shown in Profile contradicts the one on the gate.
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      const err = await service
        .changePin('user-uuid', {
          currentPin: '000000',
          newPin: '654321',
          confirmNewPin: '654321',
        })
        .catch((e: AppException) => e);

      expect(err.args?.reason).toBe('wrong_current_pin');
      expect(err.args?.attemptsLeft).toBe(2);
    });
  });

  describe('unlock-wrong-pin-persisted-counter', () => {
    it('MED-16: persists the wrong-attempt counter on the user row, not an in-process Map', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      await expect(
        service.unlock('user-uuid', { pin: '111111' }, SID),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 401 });
      expect(state.user.journalPinWrongAttempts).toBe(1);

      // A second service instance (simulating a new process/restart) reads
      // the SAME persisted counter off the user row, not a local Map — so it
      // must continue counting from 1, not restart at 0.
      const otherInstance = await buildService(em);
      await expect(
        otherInstance.unlock('user-uuid', { pin: '222222' }),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 401 });
      expect(state.user.journalPinWrongAttempts).toBe(2);

      await expect(
        otherInstance.unlock('user-uuid', { pin: '333333' }),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });
      expect(state.user.journalPinWrongAttempts).toBe(0);
    });
  });

  describe('reset-pin-while-locked', () => {
    it('resetPin rejects with AUTH-004 (423) while inside the 3h lock window', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      // user is in the 3h lock (e.g. after 3 wrong unlock attempts)
      state.user.journalPinLockedUntil = new Date(
        Date.now() + 3 * 60 * 60 * 1000,
      );

      await expect(
        service.resetPin(
          'user-uuid',
          { pin: '654321', confirmPin: '654321' },
          SID,
        ),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });

      // PIN must NOT be overwritten while locked.
      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
    });
  });

  describe('forgot-pin-reauth', () => {
    it('resetPin overwrites the PIN and clears the lock, enabling a new PIN', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      // lock it
      for (let i = 0; i < 3; i++) {
        await expect(
          service.unlock('user-uuid', { pin: '999999' }, SID),
        ).rejects.toBeDefined();
      }
      expect(state.user.journalPinLockedUntil).toBeInstanceOf(Date);

      // Re-auth (AuthService.social()) clears the lock AND stamps the
      // proof-of-reauth the gate below consumes — here simulated before reset.
      state.user.journalPinLockedUntil = undefined;
      state.user.journalReauthAt = new Date();

      const res = await service.resetPin(
        'user-uuid',
        {
          pin: '654321',
          confirmPin: '654321',
        },
        SID,
      );
      expect(res).toEqual({ reset: true, leaseId: LEASE });
      expect(state.user.journalPinHash).toBe('hash:654321');
      expect(state.user.journalPinLockedUntil).toBeNull();

      const unlock = await service.unlock('user-uuid', { pin: '654321' }, SID);
      expect(unlock).toEqual({ unlocked: true, leaseId: LEASE });
    });
  });

  /**
   * resetPin() must prove a FRESH re-authentication, not merely a valid access
   * token. Without this gate anyone holding a stolen token could overwrite the
   * PIN without knowing the old one, leaving the journal's second factor
   * enforced on the client only. The proof is `users.journal_reauth_at`,
   * stamped by AuthService.social() (which re-verifies a live IdP id_token) and
   * consumed one-shot here.
   */
  describe('reset-pin-requires-reauth', () => {
    const NEW_PIN = { pin: '654321', confirmPin: '654321' };

    beforeEach(async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
    });

    it('refuses with AUTH-003 reauth_required when no re-auth was stamped', async () => {
      const err = await service
        .resetPin('user-uuid', NEW_PIN)
        .catch((e: AppException) => e);

      expect(err).toBeInstanceOf(AppException);
      expect(err.code).toBe('AUTH-003');
      expect(err.status).toBe(403);
      expect(err.args?.reason).toBe('reauth_required');
      // The PIN must survive a refused reset.
      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
    });

    it('refuses when the stamp is older than the 5-minute window', async () => {
      state.user.journalReauthAt = new Date(
        Date.now() - JOURNAL_REAUTH_WINDOW_MS - 1_000,
      );

      const err = await service
        .resetPin('user-uuid', NEW_PIN)
        .catch((e: AppException) => e);

      expect(err.code).toBe('AUTH-003');
      expect(err.args?.reason).toBe('reauth_required');
      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
    });

    it('accepts a stamp inside the window and consumes it', async () => {
      state.user.journalReauthAt = new Date();

      await expect(
        service.resetPin('user-uuid', NEW_PIN, SID),
      ).resolves.toEqual({
        reset: true,
        leaseId: LEASE,
      });
      expect(state.user.journalPinHash).toBe('hash:654321');
      expect(state.user.journalReauthAt).toBeNull();
    });

    it('is one-shot: an immediate second reset is refused', async () => {
      state.user.journalReauthAt = new Date();
      await service.resetPin('user-uuid', NEW_PIN, SID);

      const err = await service
        .resetPin('user-uuid', { pin: '111222', confirmPin: '111222' })
        .catch((e: AppException) => e);

      expect(err.code).toBe('AUTH-003');
      expect(err.args?.reason).toBe('reauth_required');
      // The first reset's PIN stands; the refused second one changed nothing.
      expect(state.user.journalPinHash).toBe('hash:654321');
    });

    it('Risk B: keeps the stamp when the reset fails validation, so a retry works', async () => {
      const stamp = new Date();
      state.user.journalReauthAt = stamp;

      await expect(
        service.resetPin(
          'user-uuid',
          { pin: '654321', confirmPin: '000000' },
          SID,
        ),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

      // A mismatch must not burn the one-shot proof — otherwise a typo would
      // force the user through the whole IdP re-auth again.
      expect(state.user.journalReauthAt).toBe(stamp);
      await expect(
        service.resetPin('user-uuid', NEW_PIN, SID),
      ).resolves.toEqual({
        reset: true,
        leaseId: LEASE,
      });
    });

    it('checks the lock BEFORE the re-auth stamp, so a locked user still sees AUTH-004', async () => {
      state.user.journalPinLockedUntil = new Date(
        Date.now() + JOURNAL_PIN_LOCK_DURATION_MS,
      );

      const err = await service
        .resetPin('user-uuid', NEW_PIN)
        .catch((e: AppException) => e);

      expect(err.code).toBe('AUTH-004');
      expect(err.status).toBe(423);
    });
  });

  /**
   * UC-JOUR-W-03 change PIN. Distinct from resetPin: it proves knowledge of the
   * CURRENT pin rather than a fresh re-auth, so it is a second PIN-guessing
   * surface and must share unlock()'s lockout budget — a separate counter
   * would hand an attacker 6 tries instead of 3.
   */
  describe('change-pin', () => {
    const NEW = { newPin: '654321', confirmNewPin: '654321' };

    beforeEach(async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
    });

    it('replaces the hash with the correct current PIN', async () => {
      await expect(
        service.changePin('user-uuid', { currentPin: PIN, ...NEW }),
      ).resolves.toEqual({ changed: true });

      expect(state.user.journalPinHash).toBe('hash:654321');
      await expect(
        service.unlock('user-uuid', { pin: '654321' }, SID),
      ).resolves.toEqual({ unlocked: true, leaseId: LEASE });
    });

    it('S-07-01 §4a: leaves the unlock window untouched', async () => {
      // Changing the PIN is not a re-authentication — the session the user is
      // already in stays exactly as unlocked (or as close to expiry) as it was.
      const before = new Date(Date.now() + 60_000);
      state.leaseExpiresAt = before;

      await service.changePin('user-uuid', { currentPin: PIN, ...NEW });

      expect(state.leaseExpiresAt).toBe(before);
    });

    it('rejects a wrong current PIN and counts the attempt', async () => {
      await expect(
        service.changePin('user-uuid', { currentPin: '000000', ...NEW }),
      ).rejects.toMatchObject({
        code: 'VAL-001',
        args: { reason: 'wrong_current_pin' },
      });

      expect(state.user.journalPinWrongAttempts).toBe(1);
      // The PIN must survive a refused change.
      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
    });

    it("shares unlock()'s counter, so mixed attempts still lock at 3", async () => {
      // Two wrong unlocks + one wrong change = 3 wrong guesses total. If
      // changePin kept its own counter the attacker would get six.
      await expect(
        service.unlock('user-uuid', { pin: '111111' }, SID),
      ).rejects.toMatchObject({ code: 'VAL-001' });
      await expect(
        service.unlock('user-uuid', { pin: '222222' }, SID),
      ).rejects.toMatchObject({ code: 'VAL-001' });

      await expect(
        service.changePin('user-uuid', { currentPin: '333333', ...NEW }),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });

      expect(state.user.journalPinLockedUntil).toBeInstanceOf(Date);
      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
    });

    it('refuses while locked without comparing the PIN', async () => {
      state.user.journalPinLockedUntil = new Date(
        Date.now() + JOURNAL_PIN_LOCK_DURATION_MS,
      );
      hashService.comparePassword.mockClear();

      await expect(
        service.changePin('user-uuid', { currentPin: PIN, ...NEW }),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });

      // Not even a hash comparison: a locked journal is a hard gate.
      expect(hashService.comparePassword).not.toHaveBeenCalled();
    });

    it('rejects when the new PIN and its confirmation differ', async () => {
      await expect(
        service.changePin('user-uuid', {
          currentPin: PIN,
          newPin: '654321',
          confirmNewPin: '000000',
        }),
      ).rejects.toMatchObject({
        code: 'VAL-001',
        args: { reason: 'pin_mismatch' },
      });

      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
      // A mismatch is the caller's typo, not a wrong-PIN guess — it must not
      // burn an attempt from the lockout budget.
      expect(state.user.journalPinWrongAttempts).toBe(0);
    });

    it('rejects when no PIN has been set yet', async () => {
      state.user.journalPinHash = undefined;

      await expect(
        service.changePin('user-uuid', { currentPin: PIN, ...NEW }),
      ).rejects.toMatchObject({
        code: 'VAL-001',
        args: { reason: 'journal_pin_required' },
      });
    });

    it('clears accumulated wrong attempts on success', async () => {
      await expect(
        service.unlock('user-uuid', { pin: '111111' }, SID),
      ).rejects.toMatchObject({ code: 'VAL-001' });
      expect(state.user.journalPinWrongAttempts).toBe(1);

      await service.changePin('user-uuid', { currentPin: PIN, ...NEW });

      expect(state.user.journalPinWrongAttempts).toBe(0);
    });
  });

  describe('create-entry-no-backdate', () => {
    it('sets entryTimestamp to now and rejects a past client timestamp (VAL-001)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      const past = new Date(Date.now() - 60_000);
      await expect(
        service.createEntry(
          'user-uuid',
          { body: 'hi', entryTimestamp: past },
          SID,
          LEASE,
        ),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

      const dto = await service.createEntry(
        'user-uuid',
        { body: 'hello' },
        SID,
        LEASE,
      );
      expect(dto.body).toBe('hello'); // decrypted transparently
      expect(dto.entryTimestamp).toBeInstanceOf(Date);
      expect(Math.abs(dto.entryTimestamp.getTime() - Date.now())).toBeLessThan(
        5_000,
      );
      expect(dto.calendarDayId).toBeDefined();
    });
  });

  describe('calendar-day-upsert', () => {
    it('creates a single CalendarDay with has_journal=true for the day (reused across entries)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      await service.createEntry('user-uuid', { body: 'one' }, SID, LEASE);
      await service.createEntry('user-uuid', { body: 'two' }, SID, LEASE);

      expect(state.calendarDays).toHaveLength(1);
      expect(state.calendarDays[0].hasJournal).toBe(true);
    });
  });

  describe('calendar-day-upsert-race', () => {
    it('MED-15: recovers from a concurrent first-entry-of-day create instead of crashing', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      // Simulate the losing CalendarDay insert hitting its unique constraint.
      em.flush.mockImplementationOnce(() =>
        Promise.reject(
          new UniqueConstraintViolationException(
            new Error('duplicate key value violates unique constraint'),
          ),
        ),
      );

      const dto = await service.createEntry(
        'user-uuid',
        { body: 'race' },
        SID,
        LEASE,
      );

      expect(dto.body).toBe('race');
      expect(dto.calendarDayId).toBeDefined();
    });
  });

  describe('create-delete-transactional', () => {
    it('MED-17: wraps createEntry writes in em.transactional', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      em.transactional.mockClear();

      await service.createEntry('user-uuid', { body: 'tx' }, SID, LEASE);

      expect(em.transactional).toHaveBeenCalledTimes(1);
    });

    it('MED-17: wraps deleteEntry writes in em.transactional', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      const created = await service.createEntry(
        'user-uuid',
        { body: 'tx' },
        SID,
        LEASE,
      );
      em.transactional.mockClear();

      await service.deleteEntry('user-uuid', created.id, SID, LEASE);

      expect(em.transactional).toHaveBeenCalledTimes(1);
    });
  });

  describe('delete-entry-hard', () => {
    it('hard-deletes the row and clears has_journal when no entries remain', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      const created = await service.createEntry(
        'user-uuid',
        { body: 'bye' },
        SID,
        LEASE,
      );
      const calendarDayId = created.calendarDayId;
      const createdAt = created.createdAt;
      void createdAt;

      const res = await service.deleteEntry(
        'user-uuid',
        created.id,
        SID,
        LEASE,
      );
      expect(res).toEqual({ deleted: true });
      expect(em.flush).toHaveBeenCalled();
      expect(state.entries.find((e) => e.id === created.id)).toBeUndefined();

      // no entries remain for the day → has_journal cleared
      const cd = state.calendarDays.find((c) => c.id === calendarDayId);
      expect(cd?.hasJournal).toBe(false);
    });

    it('throws NotFound (RES-001) for a missing entry (HIGH-09)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      await expect(
        service.deleteEntry('user-uuid', 'missing-id', SID, LEASE),
      ).rejects.toMatchObject({ code: 'RES-001', status: 404 });
    });
  });

  /**
   * REQ-JOUR-003. The endpoint takes an explicit `enabled` rather than
   * flipping whatever it finds: a blind toggle desynchronises the moment two
   * devices (or a retried request) act on a stale view, and consent is
   * precisely the flag that must never end up the opposite of what the user
   * chose.
   */
  describe('ai-optin', () => {
    beforeEach(async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
    });

    it('sets the flag to the requested value', async () => {
      await expect(
        service.setAiOptin('user-uuid', { enabled: true }, SID, LEASE),
      ).resolves.toEqual({ journalAiOptin: true });
      expect(state.user.journalAiOptin).toBe(true);

      await expect(
        service.setAiOptin('user-uuid', { enabled: false }, SID, LEASE),
      ).resolves.toEqual({ journalAiOptin: false });
      expect(state.user.journalAiOptin).toBe(false);
    });

    it('is idempotent: enabling twice leaves it enabled', async () => {
      await service.setAiOptin('user-uuid', { enabled: true }, SID, LEASE);
      await expect(
        service.setAiOptin('user-uuid', { enabled: true }, SID, LEASE),
      ).resolves.toEqual({ journalAiOptin: true });
    });

    it('requires an unlocked journal (AUTH-013)', async () => {
      // Consent ABOUT journal content is gated behind journal access — the
      // reason this endpoint lives in the journal module at all.
      state.leaseExpiresAt = new Date(Date.now() - 1000);

      await expect(
        service.setAiOptin('user-uuid', { enabled: true }, SID, LEASE),
      ).rejects.toMatchObject({ code: 'AUTH-013', status: 401 });
      expect(state.user.journalAiOptin).toBe(false);
    });
  });

  describe('ownership / auth', () => {
    it('updateEntry throws NotFound (RES-001) for a non-owned/missing entry (HIGH-09)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      await expect(
        service.updateEntry('user-uuid', 'missing', { body: 'x' }, SID, LEASE),
      ).rejects.toMatchObject({ code: 'RES-001', status: 404 });
    });

    it('throws AUTH-001 for an unknown/deleted userId (HIGH-09)', async () => {
      await expect(
        service.createEntry('no-such-user', { body: 'hi' }, SID, LEASE),
      ).rejects.toMatchObject({ code: 'AUTH-001', status: 401 });
    });

    it('throws AUTH-013, not AUTH-001, once the sliding unlock window has expired', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      // Simulate an idle-expired session — PIN is set, but the sliding
      // unlock window (HIGH-08) has lapsed, so CRUD access must be denied.
      state.leaseExpiresAt = new Date(Date.now() - 1000);

      // AUTH-001 means "your session is dead" and the mobile
      // TokenInterceptor force-logs-out the whole app when it sees that code
      // (AppErrorCodeConstants.requiresForceLogout). A journal that idled for
      // 15 minutes is an ordinary re-lock, not a dead session — reusing
      // AUTH-001 here would eject the user from the entire app.
      await expect(
        service.createEntry('user-uuid', { body: 'hi' }, SID, LEASE),
      ).rejects.toMatchObject({ code: 'AUTH-013', status: 401 });
    });

    it('still throws AUTH-001 for an unknown/deleted user, which IS a dead session', async () => {
      await expect(
        service.createEntry('no-such-user', { body: 'hi' }, SID, LEASE),
      ).rejects.toMatchObject({ code: 'AUTH-001', status: 401 });
    });
  });

  describe('locked-until-in-auth-004-args', () => {
    it('carries lockedUntil in the AUTH-004 args so the client can render the countdown', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      // 3rd wrong attempt — the throw that FIRST sets the lock must already
      // carry the freshly-assigned lockedUntil, not an empty args bag.
      await expect(
        service.unlock('user-uuid', { pin: '111111' }, SID),
      ).rejects.toBeDefined();
      await expect(
        service.unlock('user-uuid', { pin: '222222' }, SID),
      ).rejects.toBeDefined();

      const onLock = await service
        .unlock('user-uuid', { pin: '333333' })
        .catch((e: AppException) => e);
      expect(onLock).toBeInstanceOf(AppException);
      expect(onLock.code).toBe('AUTH-004');
      expect(onLock.args?.lockedUntil).toBe(
        state.user.journalPinLockedUntil!.toISOString(),
      );

      // A later attempt inside the window reports the SAME deadline, so a
      // client that restarts mid-lock still renders a correct countdown.
      const whileLocked = await service
        .unlock('user-uuid', { pin: PIN })
        .catch((e: AppException) => e);
      expect(whileLocked.code).toBe('AUTH-004');
      expect(whileLocked.args?.lockedUntil).toBe(
        state.user.journalPinLockedUntil!.toISOString(),
      );
    });

    it('carries lockedUntil when resetPin is refused during the lock window', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      state.user.journalPinLockedUntil = new Date(
        Date.now() + 3 * 60 * 60 * 1000,
      );

      const err = await service
        .resetPin('user-uuid', { pin: '654321', confirmPin: '654321' })
        .catch((e: AppException) => e);
      expect(err.code).toBe('AUTH-004');
      expect(err.args?.lockedUntil).toBe(
        state.user.journalPinLockedUntil.toISOString(),
      );
    });
  });

  describe('entry-title', () => {
    it('round-trips an optional title through create and returns it on the DTO', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      const withTitle = await service.createEntry(
        'user-uuid',
        {
          body: 'hello',
          title: 'Solitary Shadows',
        },
        SID,
        LEASE,
      );
      expect(withTitle.title).toBe('Solitary Shadows');

      // Title is optional — an entry created without one reports null rather
      // than undefined, so the client can distinguish "no title" reliably.
      const withoutTitle = await service.createEntry(
        'user-uuid',
        {
          body: 'untitled',
        },
        SID,
        LEASE,
      );
      expect(withoutTitle.title).toBeNull();
    });

    it('updates title and body while leaving entryTimestamp/calendarDayId immutable (R-06)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      const created = await service.createEntry(
        'user-uuid',
        {
          body: 'first',
          title: 'Old title',
        },
        SID,
        LEASE,
      );

      const updated = await service.updateEntry(
        'user-uuid',
        created.id,
        {
          body: 'second',
          title: 'New title',
        },
        SID,
        LEASE,
      );

      expect(updated.body).toBe('second');
      expect(updated.title).toBe('New title');
      expect(updated.entryTimestamp.getTime()).toBe(
        created.entryTimestamp.getTime(),
      );
      expect(updated.calendarDayId).toBe(created.calendarDayId);
    });

    it('clears a stored title when the update sends an explicit null', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      const created = await service.createEntry(
        'user-uuid',
        {
          body: 'first',
          title: 'Remove me',
        },
        SID,
        LEASE,
      );

      // @IsOptional() skips validation for null as well as undefined, so an
      // explicit null reaches the service — distinct from omitting the field,
      // which keeps the stored title.
      const updated = await service.updateEntry(
        'user-uuid',
        created.id,
        {
          body: 'first',
          title: null,
        },
        SID,
        LEASE,
      );

      expect(updated.title).toBeNull();
    });

    it('leaves an existing title untouched when the update omits it', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      const created = await service.createEntry(
        'user-uuid',
        {
          body: 'first',
          title: 'Keep me',
        },
        SID,
        LEASE,
      );

      const updated = await service.updateEntry(
        'user-uuid',
        created.id,
        {
          body: 'body only',
        },
        SID,
        LEASE,
      );

      expect(updated.title).toBe('Keep me');
      expect(updated.body).toBe('body only');
    });
  });

  describe('entries-day-filter', () => {
    it('narrows the list to a single calendar day when ?day= is supplied', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      const entry = await service.createEntry(
        'user-uuid',
        { body: 'today' },
        SID,
        LEASE,
      );

      // The day the entry landed on, in the user's timezone.
      const today = state.calendarDays[0].day as Date;
      const todayStr = today.toISOString().slice(0, 10);

      const sameDay = await service.getEntries(
        'user-uuid',
        {
          page: 1,
          limit: 20,
          day: todayStr,
        },
        SID,
        LEASE,
      );
      expect(sameDay.data.map((e) => e.id)).toContain(entry.id);

      // A day with no CalendarDay row yields an empty page, not every entry —
      // a missing filter would silently return the whole list here.
      const otherDay = await service.getEntries(
        'user-uuid',
        {
          page: 1,
          limit: 20,
          day: '1999-01-01',
        },
        SID,
        LEASE,
      );
      expect(otherDay.data).toHaveLength(0);
    });

    it('yields an empty page for a syntactically valid but impossible date', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      await service.createEntry('user-uuid', { body: 'today' }, SID, LEASE);

      // The DTO regex (\d{4}-\d{2}-\d{2}) admits dates that do not exist, so
      // the service must not hand an Invalid Date to the ORM — that would
      // surface as a scrubbed 500 instead of an ordinary empty result.
      const result = await service.getEntries(
        'user-uuid',
        {
          page: 1,
          limit: 20,
          day: '0000-00-00',
        },
        SID,
        LEASE,
      );
      expect(result.data).toHaveLength(0);
    });

    it('returns every entry when ?day= is omitted', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      await service.createEntry('user-uuid', { body: 'one' }, SID, LEASE);

      const all = await service.getEntries(
        'user-uuid',
        {
          page: 1,
          limit: 20,
        },
        SID,
        LEASE,
      );
      expect(all.data).toHaveLength(1);
    });
  });

  describe('calendar-month', () => {
    it('returns the days of the requested month that have a journal entry', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      await service.createEntry('user-uuid', { body: 'today' }, SID, LEASE);

      const day = state.calendarDays[0].day as Date;
      const month = day.toISOString().slice(0, 7); // YYYY-MM

      const result = await service.getCalendarMonth(
        'user-uuid',
        { month },
        SID,
        LEASE,
      );

      expect(result).toEqual([
        {
          day: day.toISOString().slice(0, 10),
          hasJournal: true,
          hasEvent: false,
        },
      ]);
    });

    it('includes a day that only has an event, and reports both markers', async () => {
      // UC-JOUR-S-02 puts journal and events on ONE axis. A hard
      // `hasJournal: true` filter made an event-only day invisible, so the
      // client could never draw it however it wanted to.
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      state.calendarDays.push({
        id: 'cal-event-only',
        userId: 'user-uuid',
        day: new Date(Date.UTC(2026, 8, 7)),
        hasJournal: false,
        hasEvent: true,
      });

      const result = await service.getCalendarMonth(
        'user-uuid',
        {
          month: '2026-09',
        },
        SID,
        LEASE,
      );

      expect(result).toEqual([
        { day: '2026-09-07', hasJournal: false, hasEvent: true },
      ]);
    });

    it('omits a day carrying neither marker', async () => {
      // Widening the filter must not turn it into "return every row".
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      state.calendarDays.push({
        id: 'cal-empty',
        userId: 'user-uuid',
        day: new Date(Date.UTC(2026, 8, 9)),
        hasJournal: false,
        hasEvent: false,
      });

      const result = await service.getCalendarMonth(
        'user-uuid',
        {
          month: '2026-09',
        },
        SID,
        LEASE,
      );

      expect(result).toEqual([]);
    });

    it('returns the month ascending by day and omits days without a journal', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      // Seeded out of order, and with one day flagged has_journal=false, so a
      // dropped orderBy or a missing hasJournal filter both fail here.
      state.calendarDays.push(
        {
          id: 'c3',
          userId: 'user-uuid',
          day: new Date('2026-10-20T00:00:00.000Z'),
          hasJournal: true,
        },
        {
          id: 'c1',
          userId: 'user-uuid',
          day: new Date('2026-10-02T00:00:00.000Z'),
          hasJournal: true,
        },
        {
          id: 'c2',
          userId: 'user-uuid',
          day: new Date('2026-10-11T00:00:00.000Z'),
          hasJournal: false,
        },
      );

      const result = await service.getCalendarMonth(
        'user-uuid',
        {
          month: '2026-10',
        },
        SID,
        LEASE,
      );

      expect(result).toEqual([
        { day: '2026-10-02', hasJournal: true },
        { day: '2026-10-20', hasJournal: true },
      ]);
    });

    it('excludes days belonging to an adjacent month', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      // Boundary check: the last day of the previous month and the first of the
      // next must both fall outside the [start, end) range.
      state.calendarDays.push(
        {
          id: 'a',
          userId: 'user-uuid',
          day: new Date('2026-11-30T00:00:00.000Z'),
          hasJournal: true,
        },
        {
          id: 'b',
          userId: 'user-uuid',
          day: new Date('2026-12-01T00:00:00.000Z'),
          hasJournal: true,
        },
        {
          id: 'c',
          userId: 'user-uuid',
          day: new Date('2026-12-31T00:00:00.000Z'),
          hasJournal: true,
        },
        {
          id: 'd',
          userId: 'user-uuid',
          day: new Date('2027-01-01T00:00:00.000Z'),
          hasJournal: true,
        },
      );

      // December also exercises the year rollover in the exclusive end bound.
      const result = await service.getCalendarMonth(
        'user-uuid',
        {
          month: '2026-12',
        },
        SID,
        LEASE,
      );

      expect(result.map((d) => d.day)).toEqual(['2026-12-01', '2026-12-31']);
    });

    it('never returns another user calendar days', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);

      state.calendarDays.push(
        {
          id: 'mine',
          userId: 'user-uuid',
          day: new Date('2026-10-05T00:00:00.000Z'),
          hasJournal: true,
        },
        {
          id: 'theirs',
          userId: 'other-user',
          day: new Date('2026-10-06T00:00:00.000Z'),
          hasJournal: true,
        },
      );

      const result = await service.getCalendarMonth(
        'user-uuid',
        {
          month: '2026-10',
        },
        SID,
        LEASE,
      );

      expect(result.map((d) => d.day)).toEqual(['2026-10-05']);
    });

    it('returns an empty list for a month with no entries', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      await service.createEntry('user-uuid', { body: 'today' }, SID, LEASE);

      const result = await service.getCalendarMonth(
        'user-uuid',
        {
          month: '1999-01',
        },
        SID,
        LEASE,
      );
      expect(result).toEqual([]);
    });

    it('requires an unlocked journal (AUTH-013) like every other read', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN }, SID);
      state.leaseExpiresAt = new Date(Date.now() - 1000);

      await expect(
        service.getCalendarMonth('user-uuid', { month: '2026-10' }, SID, LEASE),
      ).rejects.toMatchObject({ code: 'AUTH-013', status: 401 });
    });
  });
});
