import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import { HashService } from '@common/security/services/hash.service';
import { AppException } from '@common/exceptions';
import { PaginatedResponseDto, PaginationMeta } from '@common/dto';
import { paginate } from '@common/helpers';
import { User } from '@/modules/users/entities/user.entity';
import { CalendarDay } from '../entities/calendar-day.entity';
import { JournalEntry } from '../entities/journal-entry.entity';
import {
  JOURNAL_PIN_MAX_WRONG_ATTEMPTS,
  JOURNAL_PIN_LOCK_DURATION_MS,
  JOURNAL_REAUTH_WINDOW_MS,
  JOURNAL_UNLOCK_IDLE_MS,
} from '../constants';
import type {
  CalendarDayDto,
  CalendarMonthQueryDto,
  ChangePinDto,
  CreateJournalEntryDto,
  JournalEntryDto,
  ListJournalEntriesQueryDto,
  ResetPinDto,
  SetAiOptinDto,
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
   * POST /journal/pin/reset — forgot-PIN recovery. Requires a FRESH re-auth
   * (`users.journal_reauth_at`, stamped by AuthService.social()), not merely a
   * valid access token: otherwise anyone holding a stolen token could overwrite
   * the PIN without knowing the old one, and the journal's second factor would
   * be enforced on the client only. Never leaks/recovers the old PIN.
   */
  async resetPin(userId: string, dto: ResetPinDto): Promise<{ reset: true }> {
    const user = await this.requireUser(userId);
    // The lock is a real gate (REQ-JOUR-001 pin-lockout): resetPin must respect
    // it. Only re-auth via AuthService.social()/refresh() clears the lock, so a
    // user in the 3h lock cannot bypass it by resetting the PIN directly.
    if (this.isLocked(user)) {
      throw this.lockedException(user);
    }
    if (!this.hasFreshReauth(user)) {
      throw new AppException('AUTH-003', 403, { reason: 'reauth_required' });
    }
    if (dto.pin !== dto.confirmPin) {
      throw new AppException('VAL-001', 400, { reason: 'pin_mismatch' });
    }
    user.journalPinHash = await this.hashService.hashPassword(dto.pin);
    // One-shot: consume the proof so a single re-auth cannot reset the PIN
    // twice. Cleared ONLY here, on the success path after every validation —
    // burning it on a `pin_mismatch` typo would force the user through the
    // whole IdP re-auth again just to retry.
    user.journalReauthAt = undefined;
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

  /**
   * PATCH /journal/pin — change the PIN (UC-JOUR-W-03).
   *
   * Proves knowledge of the CURRENT PIN instead of a fresh re-auth, so unlike
   * `resetPin()` it needs no re-auth stamp. It is therefore a second
   * PIN-guessing surface and shares `unlock()`'s lockout budget via
   * `registerWrongPin()`.
   *
   * Deliberately does NOT touch `journalPinUnlockedUntil` (S-07-01 §4a):
   * changing a PIN is not a re-authentication, so the session the user is
   * already in continues exactly as it was.
   */
  async changePin(
    userId: string,
    dto: ChangePinDto,
  ): Promise<{ changed: true }> {
    const user = await this.requireUser(userId);
    if (!user.journalPinHash) {
      throw new AppException('VAL-001', 400, {
        reason: 'journal_pin_required',
      });
    }
    // Before the hash comparison: a locked journal is a hard gate, and
    // comparing first would leak one bit per request during the lockout.
    if (this.isLocked(user)) {
      throw this.lockedException(user);
    }

    const matches = await this.hashService.comparePassword(
      dto.currentPin,
      user.journalPinHash,
    );
    if (!matches) {
      await this.registerWrongPin(user, 'wrong_current_pin');
    }

    // After the current-PIN check, so a typo in the confirmation field is not
    // a way to probe whether the current PIN was right. It is the caller's own
    // mistake, not a guess, so it never costs a lockout attempt.
    if (dto.newPin !== dto.confirmNewPin) {
      throw new AppException('VAL-001', 400, { reason: 'pin_mismatch' });
    }

    user.journalPinHash = await this.hashService.hashPassword(dto.newPin);
    user.journalPinWrongAttempts = 0;
    await this.em.flush();
    return { changed: true };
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
      throw this.lockedException(user);
    }

    const matches = await this.hashService.comparePassword(
      dto.pin,
      user.journalPinHash,
    );
    if (!matches) {
      await this.registerWrongPin(user, 'wrong_pin');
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
          title: dto.title,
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

  /**
   * GET /journal/entries — list a user's entries (paginated, owner-only).
   * `query.day` (YYYY-MM-DD) narrows to a single calendar day for the calendar
   * view; a day the user has no CalendarDay row for yields an empty page.
   */
  async getEntries(
    userId: string,
    query: ListJournalEntriesQueryDto,
  ): Promise<PaginatedResponseDto<JournalEntryDto>> {
    const user = await this.requireUser(userId);
    await this.assertUnlocked(user);

    const where: Record<string, unknown> = { userId };
    if (query.day) {
      const calendarDay = await this.em.findOne(CalendarDay, {
        userId,
        day: new Date(`${query.day}T00:00:00.000Z`),
      });
      if (!calendarDay) {
        return new PaginatedResponseDto<JournalEntryDto>(
          [],
          new PaginationMeta(query.page, query.limit, 0),
        );
      }
      where.calendarDayId = calendarDay.id;
    }

    const result = await paginate(this.em, JournalEntry, where, query, {
      orderBy: { entryTimestamp: 'DESC', id: 'ASC' },
    });

    return new PaginatedResponseDto<JournalEntryDto>(
      result.data.map((entry) => this.toDto(entry)),
      result.meta,
    );
  }

  /**
   * GET /journal/calendar — the month's day markers, so the calendar can show
   * which days hold an entry without fetching every entry.
   *
   * The month boundary is resolved server-side against `user.timezone`, the same
   * zone `createEntry()` used to pick each row's `day` (see `dayFor`). Letting
   * the client send its own zone would offset the boundary from the stored rows
   * and shift markers by a day for anyone whose device zone has drifted from
   * their profile.
   *
   * Not paginated: a month is bounded at 31 rows (`backend-database-access`
   * bounded-result rule), and the calendar needs the whole month at once.
   */
  async getCalendarMonth(
    userId: string,
    query: CalendarMonthQueryDto,
  ): Promise<CalendarDayDto[]> {
    const user = await this.requireUser(userId);
    await this.assertUnlocked(user);

    const [year, month] = query.month.split('-').map(Number);
    const start = new Date(Date.UTC(year, month - 1, 1));
    const end = new Date(Date.UTC(year, month, 1)); // exclusive

    // UC-JOUR-S-02 puts journal entries and life events on ONE axis, so a day
    // carrying EITHER marker belongs in the month. The previous hard
    // `hasJournal: true` filter made an event-only day invisible to the
    // client regardless of how it wanted to draw it.
    //
    // `hasAlert` is deliberately not matched or returned: F09 Alerts is Phase
    // 2, and the column exists only for ERD parity (see the entity).
    const days = await this.em.find(
      CalendarDay,
      {
        userId,
        day: { $gte: start, $lt: end },
        $or: [{ hasJournal: true }, { hasEvent: true }],
      },
      { orderBy: { day: 'ASC' } },
    );

    return days.map((d) => ({
      day: this.dayString(d.day),
      hasJournal: d.hasJournal,
      // Always false in practice today: nothing in `src/` writes
      // `calendar_days.has_event`, and `life_events.calendar_day_id` is never
      // populated either. The contract is opened now so the client can parse
      // it, but the producer is genuinely missing — tracked as known debt
      // rather than implied by an absent field.
      hasEvent: d.hasEvent,
    }));
  }

  /** PATCH /journal/entries/:id — update body, and title when supplied. */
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
    // Omitting `title` keeps the stored one — only an explicit value replaces it.
    if (dto.title !== undefined) {
      entry.title = dto.title;
    }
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

  /**
   * PATCH /journal/ai-optin — set users.journal_ai_optin (REQ-JOUR-003).
   *
   * Takes the desired value rather than flipping the stored one: a blind
   * toggle desynchronises as soon as two devices (or one retried request) act
   * on a stale view, and consent must never land on the opposite of what the
   * user chose. Idempotent as a result.
   *
   * Keeps `assertUnlocked()`: this is consent ABOUT journal content, so it is
   * gated behind journal access — the reason it lives in this module rather
   * than with the ordinary user preferences.
   */
  async setAiOptin(
    userId: string,
    dto: SetAiOptinDto,
  ): Promise<{ journalAiOptin: boolean }> {
    const user = await this.requireUser(userId);
    await this.assertUnlocked(user);
    user.journalAiOptin = dto.enabled;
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
   * Records one wrong PIN guess and always throws — never returns.
   *
   * Shared by `unlock()` and `changePin()` on purpose: they are two doors onto
   * the same secret, so they must draw from ONE budget. With a counter each,
   * an attacker would get `JOURNAL_PIN_MAX_WRONG_ATTEMPTS` tries per door
   * instead of in total.
   *
   * MED-16: the counter lives on the user row (`journal_pin_wrong_attempts`)
   * rather than a process-local Map, so it survives a restart and is shared
   * across instances.
   *
   * @param reason the VAL-001 discriminator for the caller's surface
   *   (`wrong_pin` for unlock, `wrong_current_pin` for change).
   */
  private async registerWrongPin(user: User, reason: string): Promise<never> {
    const attempts = user.journalPinWrongAttempts + 1;
    if (attempts >= JOURNAL_PIN_MAX_WRONG_ATTEMPTS) {
      user.journalPinLockedUntil = new Date(
        Date.now() + JOURNAL_PIN_LOCK_DURATION_MS,
      );
      user.journalPinWrongAttempts = 0;
      await this.em.flush();
      throw this.lockedException(user);
    }
    user.journalPinWrongAttempts = attempts;
    await this.em.flush();
    // R-01: tell the client how many tries remain BEFORE the 3h lockout, so
    // the first warning is not the lockout itself. Reuses the existing
    // `error.meta` channel (built for AUTH-004's `lockedUntil`) rather than
    // adding a second one. Not sent on the locking throw above: AUTH-004
    // carries the deadline instead, and `attemptsLeft: 0` would be a
    // contradiction — there is no attempt left to make.
    throw new AppException('VAL-001', 401, {
      reason,
      attemptsLeft: JOURNAL_PIN_MAX_WRONG_ATTEMPTS - attempts,
    });
  }

  /**
   * Whether the user re-authenticated recently enough for resetPin() to accept
   * it. An absent stamp and an expired one are the same answer — a stale stamp
   * proves nothing about who is holding the token now.
   */
  private hasFreshReauth(user: User): boolean {
    return (
      !!user.journalReauthAt &&
      Date.now() - user.journalReauthAt.getTime() <= JOURNAL_REAUTH_WINDOW_MS
    );
  }

  /**
   * AUTH-004 carrying the lock deadline. Without `lockedUntil` the client can
   * only guess how long the 3h lockout has left — a guess that breaks across an
   * app restart or a device change, since the counter lives on the user row.
   * Call this only where the lock is known to be set.
   */
  private lockedException(user: User): AppException {
    return new AppException('AUTH-004', 423, {
      lockedUntil: user.journalPinLockedUntil?.toISOString(),
    });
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
    // Checked before the window: a locked-out journal must answer AUTH-004
    // with its deadline, not AUTH-013. They route to different screens —
    // AUTH-013 opens the PIN keypad, which a locked-out user cannot use, so
    // reporting it here strands them on a keypad that refuses every guess.
    if (this.isLocked(user)) {
      throw this.lockedException(user);
    }
    const unlocked =
      !!user.journalPinUnlockedUntil &&
      user.journalPinUnlockedUntil.getTime() > Date.now();
    if (!unlocked) {
      // AUTH-013, deliberately NOT AUTH-001. The mobile TokenInterceptor
      // force-logs-out the whole app on AUTH-001
      // (AppErrorCodeConstants.requiresForceLogout), because that code means
      // "this session is dead". A journal that idled past its 15-minute
      // window is an ordinary re-lock: the session is perfectly valid and the
      // user only needs to re-enter the PIN. Reusing AUTH-001 here would
      // eject them from the entire app instead.
      throw new AppException('AUTH-013', 401);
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

  /**
   * `CalendarDay.day` is mapped as `type: 'date'`, and the postgres driver
   * hydrates a date-only column as the string `'YYYY-MM-DD'`, not a `Date` —
   * so calling `.toISOString()` on it throws. Accepts both because nothing in
   * the mapping guarantees which one a given driver/version returns.
   */
  private dayString(day: Date | string): string {
    return typeof day === 'string'
      ? day.slice(0, 10)
      : day.toISOString().slice(0, 10);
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
      // Normalized to null so "no title" is one value on the wire, not
      // undefined-vs-null depending on how the row was written.
      title: entry.title ?? null,
      entryTimestamp: entry.entryTimestamp,
      createdAt: entry.createdAt,
      updatedAt: entry.updatedAt,
    };
  }
}
