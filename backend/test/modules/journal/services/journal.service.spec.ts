// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { randomUUID } from 'node:crypto';

import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { JournalService } from '@/modules/journal/services/journal.service';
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
      journalAiOptin: false,
    } as unknown as User,
    calendarDays: [] as Record<string, unknown>[],
    entries: [] as Record<string, unknown>[],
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
    findAndCount: jest.fn((entity: unknown, where: Record<string, unknown>) => {
      const rows =
        entity === JournalEntry
          ? state.entries.filter((e) => e.userId === where.userId)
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
        state.calendarDays.push(instance);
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
  } as Record<string, unknown>;

  // MED-17: createEntry/deleteEntry now wrap their writes in
  // `em.transactional(async (tx) => ...)` — the fake runs the callback
  // against this SAME em stub (no separate tx identity map needed for tests).
  em.transactional = jest.fn((cb: (tx: unknown) => unknown) => cb(em));

  return { em: em as unknown as EntityManager, state };
}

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
    service = await buildService(em);
  });

  describe('set-pin-first-time', () => {
    it('stores the PIN hashed, never plaintext, and gates journal use until set', async () => {
      // Mandatory: no journal use before a PIN is set.
      await expect(
        service.createEntry('user-uuid', { body: 'hi' }),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });
      await expect(
        service.getEntries('user-uuid', { page: 1, limit: 20 }),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });

      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
      expect(state.user.journalPinHash).not.toBe(PIN);
      expect(em.flush).toHaveBeenCalled();
    });

    it('rejects a PIN/confirm mismatch with VAL-001', async () => {
      await expect(
        service.setPin('user-uuid', { pin: PIN, confirmPin: '000000' }),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });
    });
  });

  describe('unlock-success', () => {
    it('unlocks with the correct PIN and resets the attempt counter', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      // a prior wrong attempt must not block a later correct one
      await expect(
        service.unlock('user-uuid', { pin: '000000' }),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 401 });

      const res = await service.unlock('user-uuid', { pin: PIN });
      expect(res).toEqual({ unlocked: true });
    });
  });

  describe('unlock-wrong-pin', () => {
    it('locks the journal (AUTH-004 / 423) on the 3rd consecutive wrong attempt, and stays locked', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });

      await expect(
        service.unlock('user-uuid', { pin: '111111' }),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 401 });
      await expect(
        service.unlock('user-uuid', { pin: '222222' }),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 401 });
      // 3rd wrong → lock
      await expect(
        service.unlock('user-uuid', { pin: '333333' }),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });

      expect(state.user.journalPinLockedUntil).toBeInstanceOf(Date);
      expect(state.user.journalPinLockedUntil!.getTime()).toBeGreaterThan(
        Date.now(),
      );

      // Correct PIN within the window is still AUTH-004 (locked).
      await expect(
        service.unlock('user-uuid', { pin: PIN }),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });
    });
  });

  describe('unlock-wrong-pin-persisted-counter', () => {
    it('MED-16: persists the wrong-attempt counter on the user row, not an in-process Map', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });

      await expect(
        service.unlock('user-uuid', { pin: '111111' }),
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
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      // user is in the 3h lock (e.g. after 3 wrong unlock attempts)
      state.user.journalPinLockedUntil = new Date(
        Date.now() + 3 * 60 * 60 * 1000,
      );

      await expect(
        service.resetPin('user-uuid', { pin: '654321', confirmPin: '654321' }),
      ).rejects.toMatchObject({ code: 'AUTH-004', status: 423 });

      // PIN must NOT be overwritten while locked.
      expect(state.user.journalPinHash).toBe(`hash:${PIN}`);
    });
  });

  describe('forgot-pin-reauth', () => {
    it('resetPin overwrites the PIN and clears the lock, enabling a new PIN', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      // lock it
      for (let i = 0; i < 3; i++) {
        await expect(
          service.unlock('user-uuid', { pin: '999999' }),
        ).rejects.toBeDefined();
      }
      expect(state.user.journalPinLockedUntil).toBeInstanceOf(Date);

      // Re-auth (AuthService) clears the lock — here simulated before reset.
      state.user.journalPinLockedUntil = undefined;

      const res = await service.resetPin('user-uuid', {
        pin: '654321',
        confirmPin: '654321',
      });
      expect(res).toEqual({ reset: true });
      expect(state.user.journalPinHash).toBe('hash:654321');
      expect(state.user.journalPinLockedUntil).toBeUndefined();

      const unlock = await service.unlock('user-uuid', { pin: '654321' });
      expect(unlock).toEqual({ unlocked: true });
    });
  });

  describe('create-entry-no-backdate', () => {
    it('sets entryTimestamp to now and rejects a past client timestamp (VAL-001)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });

      const past = new Date(Date.now() - 60_000);
      await expect(
        service.createEntry('user-uuid', { body: 'hi', entryTimestamp: past }),
      ).rejects.toMatchObject({ code: 'VAL-001', status: 400 });

      const dto = await service.createEntry('user-uuid', { body: 'hello' });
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
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      await service.createEntry('user-uuid', { body: 'one' });
      await service.createEntry('user-uuid', { body: 'two' });

      expect(state.calendarDays).toHaveLength(1);
      expect(state.calendarDays[0].hasJournal).toBe(true);
    });
  });

  describe('calendar-day-upsert-race', () => {
    it('MED-15: recovers from a concurrent first-entry-of-day create instead of crashing', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });

      // Simulate two concurrent first-entry-of-day requests: both miss the
      // findOne(CalendarDay) check, so the loser's insert hits the
      // `calendar_days_user_id_day_unique` constraint on flush. The first
      // flush() call is assertUnlocked()'s sliding-window update — let it
      // succeed — the SECOND is the CalendarDay create this test targets.
      em.flush
        .mockImplementationOnce(() => Promise.resolve())
        .mockImplementationOnce(() =>
          Promise.reject(
            new UniqueConstraintViolationException(
              new Error('duplicate key value violates unique constraint'),
            ),
          ),
        );

      const dto = await service.createEntry('user-uuid', { body: 'race' });

      expect(dto.body).toBe('race');
      expect(dto.calendarDayId).toBeDefined();
    });
  });

  describe('create-delete-transactional', () => {
    it('MED-17: wraps createEntry writes in em.transactional', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      em.transactional.mockClear();

      await service.createEntry('user-uuid', { body: 'tx' });

      expect(em.transactional).toHaveBeenCalledTimes(1);
    });

    it('MED-17: wraps deleteEntry writes in em.transactional', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      const created = await service.createEntry('user-uuid', { body: 'tx' });
      em.transactional.mockClear();

      await service.deleteEntry('user-uuid', created.id);

      expect(em.transactional).toHaveBeenCalledTimes(1);
    });
  });

  describe('delete-entry-hard', () => {
    it('hard-deletes the row and clears has_journal when no entries remain', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      const created = await service.createEntry('user-uuid', { body: 'bye' });
      const calendarDayId = created.calendarDayId;
      const createdAt = created.createdAt;
      void createdAt;

      const res = await service.deleteEntry('user-uuid', created.id);
      expect(res).toEqual({ deleted: true });
      expect(em.flush).toHaveBeenCalled();
      expect(state.entries.find((e) => e.id === created.id)).toBeUndefined();

      // no entries remain for the day → has_journal cleared
      const cd = state.calendarDays.find((c) => c.id === calendarDayId);
      expect(cd?.hasJournal).toBe(false);
    });

    it('throws NotFound (RES-001) for a missing entry (HIGH-09)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      await expect(
        service.deleteEntry('user-uuid', 'missing-id'),
      ).rejects.toMatchObject({ code: 'RES-001', status: 404 });
    });
  });

  describe('ai-optin-toggle', () => {
    it('flips users.journal_ai_optin without any vedic dependency', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      const first = await service.toggleAiOptin('user-uuid');
      expect(first.journalAiOptin).toBe(true);
      const second = await service.toggleAiOptin('user-uuid');
      expect(second.journalAiOptin).toBe(false);
    });
  });

  describe('ownership / auth', () => {
    it('updateEntry throws NotFound (RES-001) for a non-owned/missing entry (HIGH-09)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      await expect(
        service.updateEntry('user-uuid', 'missing', { body: 'x' }),
      ).rejects.toMatchObject({ code: 'RES-001', status: 404 });
    });

    it('throws AUTH-001 for an unknown/deleted userId (HIGH-09)', async () => {
      await expect(
        service.createEntry('no-such-user', { body: 'hi' }),
      ).rejects.toMatchObject({ code: 'AUTH-001', status: 401 });
    });

    it('throws AUTH-001 once the sliding unlock window has expired (HIGH-08/HIGH-09)', async () => {
      await service.setPin('user-uuid', { pin: PIN, confirmPin: PIN });
      // Simulate an idle-expired session — PIN is set, but the sliding
      // unlock window (HIGH-08) has lapsed, so CRUD access must be denied.
      state.user.journalPinUnlockedUntil = new Date(Date.now() - 1000);

      await expect(
        service.createEntry('user-uuid', { body: 'hi' }),
      ).rejects.toMatchObject({ code: 'AUTH-001', status: 401 });
    });
  });
});
