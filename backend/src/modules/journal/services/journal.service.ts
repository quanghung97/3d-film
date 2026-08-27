import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import { HashService } from '@common/security/services/hash.service';
import { AppException } from '@common/exceptions';
import { PaginationQueryDto, PaginatedResponseDto } from '@common/dto';
import { paginate } from '@common/helpers';
import { User } from '@/modules/users/entities/user.entity';
import { CalendarDay } from '../entities/calendar-day.entity';
import { JournalEntry } from '../entities/journal-entry.entity';
import {
  JOURNAL_PIN_MAX_WRONG_ATTEMPTS,
  JOURNAL_PIN_LOCK_DURATION_MS,
  JOURNAL_UNLOCK_IDLE_MS,
} from '../constants';
import type {
  CreateJournalEntryDto,
  JournalEntryDto,
  ResetPinDto,
  SetPinDto,
  UnlockDto,
  UpdateJournalEntryDto,
} from '../dto';

/**
 * F04 Journal — PIN set/unlock/reset + journal entry CRUD (REQ-JOUR-001/002/003).
 *
 * PIN is stored hashed (HashService/bcrypt) never plaintext; the journal is never
 * paywalled (PRIN-003). Wrong-unlock attempts are rate-limited via the persisted
 * `users.journal_pin_wrong_attempts` counter (MED-16 — survives a restart and is
 * shared across instances, unlike a process-local Map); the lock itself is the
 * persisted `users.journal_pin_locked_until`, REQ-JOUR-001 pin-lockout).
 */
@Injectable()
export class JournalService {
  constructor(
    private readonly em: EntityManager,
    private readonly hashService: HashService,
  ) {}

  // ── PIN management ────────────────────────────────────────────────────────

  /** POST /journal/pin — set a PIN for the first time (hashed, never plaintext). */
  async setPin(userId: string, dto: SetPinDto): Promise<{ set: true }> {
    const user = await this.requireUser(userId);
    if (user.journalPinHash) {
      throw new AppException('VAL-001', 400, {
        reason: 'journal_pin_already_set',
      });
    }
    if (dto.pin !== dto.confirmPin) {
      throw new AppException('VAL-001', 400, { reason: 'pin_mismatch' });
    }
    user.journalPinHash = await this.hashService.hashPassword(dto.pin);
    user.journalPinLockedUntil = undefined;
    // HIGH-08: setting a PIN for the first time immediately grants a sliding
    // unlock window — otherwise the client would have to unlock() again right
    // after setPin() before any CRUD call would succeed.
    user.journalPinUnlockedUntil = new Date(
      Date.now() + JOURNAL_UNLOCK_IDLE_MS,
    );
    user.journalPinWrongAttempts = 0;
    await this.em.flush();
    return { set: true };
  }

  /**
   * POST /journal/pin/reset — forgot-PIN recovery. Re-auth (handled by the JWT
   * guard + AuthService clearing the lock) permits overwriting the PIN with a
   * fresh one. Never leaks/recovers the old PIN.
   */
  async resetPin(userId: string, dto: ResetPinDto): Promise<{ reset: true }> {
    const user = await this.requireUser(userId);
    // The lock is a real gate (REQ-JOUR-001 pin-lockout): resetPin must respect
    // it. Only re-auth via AuthService.social()/refresh() clears the lock, so a
    // user in the 3h lock cannot bypass it by resetting the PIN directly.
    if (this.isLocked(user)) {
      throw new AppException('AUTH-004', 423);
    }
    if (dto.pin !== dto.confirmPin) {
      throw new AppException('VAL-001', 400, { reason: 'pin_mismatch' });
    }
    user.journalPinHash = await this.hashService.hashPassword(dto.pin);
    // Re-auth already cleared the lock; defensively clear it here too so reset
    // always yields an unlocked journal.
    user.journalPinLockedUntil = undefined;
    // HIGH-08: resetting the PIN also grants an immediate sliding unlock
    // window, same reasoning as setPin() above.
    user.journalPinUnlockedUntil = new Date(
      Date.now() + JOURNAL_UNLOCK_IDLE_MS,
    );
    user.journalPinWrongAttempts = 0;
    await this.em.flush();
    return { reset: true };
  }

  /** POST /journal/unlock — unlock the journal session with the PIN. */
  async unlock(userId: string, dto: UnlockDto): Promise<{ unlocked: true }> {
    const user = await this.requireUser(userId);
    if (!user.journalPinHash) {
      throw new AppException('VAL-001', 400, {
        reason: 'journal_pin_required',
      });
    }
    if (this.isLocked(user)) {
      throw new AppException('AUTH-004', 423);
    }

    const matches = await this.hashService.comparePassword(
      dto.pin,
      user.journalPinHash,
    );
    if (!matches) {
      // MED-16: the counter lives on the user row (`journal_pin_wrong_attempts`)
      // instead of a process-local Map — survives a restart and is shared
      // across instances.
      const attempts = user.journalPinWrongAttempts + 1;
      if (attempts >= JOURNAL_PIN_MAX_WRONG_ATTEMPTS) {
        user.journalPinLockedUntil = new Date(
          Date.now() + JOURNAL_PIN_LOCK_DURATION_MS,
        );
        user.journalPinWrongAttempts = 0;
        await this.em.flush();
        throw new AppException('AUTH-004', 423);
      }
      user.journalPinWrongAttempts = attempts;
      await this.em.flush();
      throw new AppException('VAL-001', 401, { reason: 'wrong_pin' });
    }

    // Correct PIN — clear any accumulated attempts and grant a sliding unlock
    // window (HIGH-08). Every journal CRUD call re-slides this forward via
    // assertUnlocked(); 15 idle minutes re-locks the journal.
    user.journalPinWrongAttempts = 0;
    user.journalPinUnlockedUntil = new Date(
      Date.now() + JOURNAL_UNLOCK_IDLE_MS,
    );
    await this.em.flush();
    return { unlocked: true };
  }

  // ── Entry CRUD ─────────────────────────────────────────────────────────────

  /** POST /journal/entries — create a journal entry (no backdate). */
  async createEntry(
    userId: string,
    dto: CreateJournalEntryDto,
  ): Promise<JournalEntryDto> {
    const user = await this.requireUser(userId);
    await this.assertUnlocked(user);

    // REQ-JOUR-03 — server owns the timestamp; reject a past client value.
    const now = new Date();
    if (dto.entryTimestamp && dto.entryTimestamp.getTime() < now.getTime()) {
      throw new AppException('VAL-001', 400, { reason: 'no_backdate' });
    }

    const day = this.dayFor(now, user.timezone);

    // MED-17: CalendarDay upsert + JournalEntry insert commit atomically — a
    // failure between the two must not leave a CalendarDay row with no entry
    // (or an entry pointing at a CalendarDay that never committed).
    const entry = await this.em.transactional(async (tx) => {
      const calendarDay = await this.upsertCalendarDay(tx, user.id, day);

      const created = tx.create(
        JournalEntry,
        {
          userId: user.id,
          calendarDayId: calendarDay.id,
          body: dto.body,
          entryTimestamp: now,
        },
        { partial: true },
      );
      tx.persist(created);
      await tx.flush();
      return created;
    });

    return this.toDto(entry);
  }

  /** GET /journal/entries — list a user's entries (paginated, owner-only). */
  async getEntries(
    userId: string,
    query: PaginationQueryDto,
  ): Promise<PaginatedResponseDto<JournalEntryDto>> {
    const user = await this.requireUser(userId);
    await this.assertUnlocked(user);

    const result = await paginate(this.em, JournalEntry, { userId }, query, {
      orderBy: { entryTimestamp: 'DESC', id: 'ASC' },
    });

    return new PaginatedResponseDto<JournalEntryDto>(
      result.data.map((entry) => this.toDto(entry)),
      result.meta,
    );
  }

  /** PATCH /journal/entries/:id — optional update of body only. */
  async updateEntry(
    userId: string,
    id: string,
    dto: UpdateJournalEntryDto,
  ): Promise<JournalEntryDto> {
    const user = await this.requireUser(userId);
    await this.assertUnlocked(user);

    const entry = await this.em.findOne(JournalEntry, { id, userId });
    if (!entry) {
      throw new AppException('RES-001', 404);
    }
    entry.body = dto.body; // re-encrypted on flush via EncryptedType
    await this.em.flush();
    return this.toDto(entry);
  }

  /** DELETE /journal/entries/:id — HARD delete (no undo). */
  async deleteEntry(userId: string, id: string): Promise<{ deleted: true }> {
    const user = await this.requireUser(userId);
    await this.assertUnlocked(user);

    // MED-17: the entry delete + the day's has_journal clear commit
    // atomically — a failure between the two must not leave has_journal=true
    // for a day with zero remaining entries (or vice versa).
    await this.em.transactional(async (tx) => {
      const entry = await tx.findOne(JournalEntry, { id, userId });
      if (!entry) {
        throw new AppException('RES-001', 404);
      }
      const calendarDayId = entry.calendarDayId;
      tx.remove(entry);
      await tx.flush();

      // REQ-JOUR-04 — clear the day's has_journal marker if no entries remain.
      const remaining = await tx.count(JournalEntry, { calendarDayId });
      if (remaining === 0) {
        const calendarDay = await tx.findOne(CalendarDay, {
          id: calendarDayId,
        });
        if (calendarDay && calendarDay.hasJournal) {
          calendarDay.hasJournal = false;
          await tx.flush();
        }
      }
    });
    return { deleted: true };
  }

  /** PATCH /journal/ai-optin — flip users.journal_ai_optin (no vedic dependency). */
  async toggleAiOptin(userId: string): Promise<{ journalAiOptin: boolean }> {
    const user = await this.requireUser(userId);
    await this.assertUnlocked(user);
    user.journalAiOptin = !user.journalAiOptin;
    await this.em.flush();
    return { journalAiOptin: user.journalAiOptin };
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────

  private isLocked(user: User): boolean {
    return (
      !!user.journalPinLockedUntil &&
      user.journalPinLockedUntil.getTime() > Date.now()
    );
  }

  /**
   * HIGH-08: "PIN is set" and "journal is unlocked" are different states — a
   * set PIN with no active session must NOT grant CRUD access. Requires an
   * unexpired journalPinUnlockedUntil (granted by unlock()/setPin()/resetPin()),
   * then slides the window forward another JOURNAL_UNLOCK_IDLE_MS so continued
   * activity keeps the session alive.
   */
  private async assertUnlocked(user: User): Promise<void> {
    if (!user.journalPinHash) {
      throw new AppException('VAL-001', 400, {
        reason: 'journal_pin_required',
      });
    }
    const unlocked =
      !!user.journalPinUnlockedUntil &&
      user.journalPinUnlockedUntil.getTime() > Date.now();
    if (!unlocked) {
      throw new AppException('AUTH-001', 401);
    }
    user.journalPinUnlockedUntil = new Date(
      Date.now() + JOURNAL_UNLOCK_IDLE_MS,
    );
    await this.em.flush();
  }

  private async requireUser(userId: string): Promise<User> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user || user.deletedAt) {
      throw new AppException('AUTH-001', 401);
    }
    return user;
  }

  /**
   * Find-or-create the day's CalendarDay with has_journal=true. Takes the
   * caller's (possibly transactional) `EntityManager` so it commits atomically
   * with the JournalEntry insert in `createEntry()` (MED-17).
   *
   * MED-15: check-then-act, so two concurrent first-entry-of-day requests can
   * both miss the `findOne` above and both attempt to insert — the entity-level
   * unique constraint `calendar_days_user_id_day_unique` rejects the loser's
   * insert. On that conflict, re-fetch and return the row the winner created
   * instead of surfacing a 500 (mirrors AuthService.social()'s BEH-9 and
   * SynastryWalletService.ensureWallet()).
   */
  private async upsertCalendarDay(
    em: EntityManager,
    userId: string,
    day: Date,
  ): Promise<CalendarDay> {
    const existing = await em.findOne(CalendarDay, { userId, day });
    if (existing) {
      if (!existing.hasJournal) {
        existing.hasJournal = true;
        await em.flush();
      }
      return existing;
    }

    const calendarDay = em.create(
      CalendarDay,
      { userId, day, hasJournal: true },
      { partial: true },
    );
    em.persist(calendarDay);
    try {
      await em.flush();
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException) {
        const winner = await em.findOne(CalendarDay, { userId, day });
        if (winner) return winner;
      }
      throw err;
    }
    return calendarDay;
  }

  private dayFor(now: Date, timezone: string): Date {
    const dayStr = new Intl.DateTimeFormat('en-CA', {
      timeZone: timezone,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
    }).format(now); // en-CA → "YYYY-MM-DD"
    return new Date(`${dayStr}T00:00:00.000Z`);
  }

  private toDto(entry: JournalEntry): JournalEntryDto {
    return {
      id: entry.id,
      calendarDayId: entry.calendarDayId,
      body: entry.body, // decrypted transparently by EncryptedType on read
      entryTimestamp: entry.entryTimestamp,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
    };
  }
}
