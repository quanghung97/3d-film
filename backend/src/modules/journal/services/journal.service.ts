import { Injectable, NotFoundException, UnauthorizedException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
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
 * paywalled (PRIN-003). Wrong-unlock attempts are rate-limited in-memory
 * (no persisted counter column — single-instance MVP; the lock itself is the
 * persisted `users.journal_pin_locked_until`, REQ-JOUR-001 pin-lockout).
 */
@Injectable()
export class JournalService {
  /** Consecutive wrong-unlock counters, keyed by userId (process-local). */
  private readonly wrongAttempts = new Map<string, number>();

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
    this.wrongAttempts.delete(userId);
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
    this.wrongAttempts.delete(userId);
    await this.em.flush();
    return { reset: true };
  }

  /** POST /journal/unlock — unlock the journal session with the PIN. */
  async unlock(userId: string, dto: UnlockDto): Promise<{ unlocked: true }> {
    const user = await this.requireUser(userId);
    if (!user.journalPinHash) {
      throw new AppException('VAL-001', 400, { reason: 'journal_pin_required' });
    }
    if (this.isLocked(user)) {
      throw new AppException('AUTH-004', 423);
    }

    const matches = await this.hashService.comparePassword(
      dto.pin,
      user.journalPinHash,
    );
    if (!matches) {
      const attempts = (this.wrongAttempts.get(userId) ?? 0) + 1;
      if (attempts >= JOURNAL_PIN_MAX_WRONG_ATTEMPTS) {
        user.journalPinLockedUntil = new Date(
          Date.now() + JOURNAL_PIN_LOCK_DURATION_MS,
        );
        this.wrongAttempts.delete(userId);
        await this.em.flush();
        throw new AppException('AUTH-004', 423);
      }
      this.wrongAttempts.set(userId, attempts);
      throw new AppException('VAL-001', 401, { reason: 'wrong_pin' });
    }

    // Correct PIN — clear any accumulated attempts.
    this.wrongAttempts.delete(userId);
    return { unlocked: true };
  }

  // ── Entry CRUD ─────────────────────────────────────────────────────────────

  /** POST /journal/entries — create a journal entry (no backdate). */
  async createEntry(
    userId: string,
    dto: CreateJournalEntryDto,
  ): Promise<JournalEntryDto> {
    const user = await this.requireUser(userId);
    this.assertPinSet(user);

    // REQ-JOUR-03 — server owns the timestamp; reject a past client value.
    const now = new Date();
    if (dto.entryTimestamp && dto.entryTimestamp.getTime() < now.getTime()) {
      throw new AppException('VAL-001', 400, { reason: 'no_backdate' });
    }

    const day = this.dayFor(now, user.timezone);
    const calendarDay = await this.upsertCalendarDay(user.id, day);

    const entry = this.em.create(
      JournalEntry,
      {
        userId: user.id,
        calendarDayId: calendarDay.id,
        body: dto.body,
        entryTimestamp: now,
      },
      { partial: true },
    );
    this.em.persist(entry);
    await this.em.flush();

    return this.toDto(entry);
  }

  /** GET /journal/entries — list a user's entries (paginated, owner-only). */
  async getEntries(
    userId: string,
    query: PaginationQueryDto,
  ): Promise<PaginatedResponseDto<JournalEntryDto>> {
    const user = await this.requireUser(userId);
    this.assertPinSet(user);

    const result = await paginate(
      this.em,
      JournalEntry,
      { userId },
      query,
      { orderBy: { entryTimestamp: 'DESC', id: 'ASC' } },
    );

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
    this.assertPinSet(user);

    const entry = await this.em.findOne(JournalEntry, { id, userId });
    if (!entry) {
      throw new NotFoundException('Journal entry not found'); // RES-001
    }
    entry.body = dto.body; // re-encrypted on flush via EncryptedType
    await this.em.flush();
    return this.toDto(entry);
  }

  /** DELETE /journal/entries/:id — HARD delete (no undo). */
  async deleteEntry(userId: string, id: string): Promise<{ deleted: true }> {
    const user = await this.requireUser(userId);
    this.assertPinSet(user);

    const entry = await this.em.findOne(JournalEntry, { id, userId });
    if (!entry) {
      throw new NotFoundException('Journal entry not found'); // RES-001
    }
    const calendarDayId = entry.calendarDayId;
    this.em.remove(entry);
    await this.em.flush();

    // REQ-JOUR-04 — clear the day's has_journal marker if no entries remain.
    const remaining = await this.em.count(JournalEntry, { calendarDayId });
    if (remaining === 0) {
      const calendarDay = await this.em.findOne(CalendarDay, {
        id: calendarDayId,
      });
      if (calendarDay && calendarDay.hasJournal) {
        calendarDay.hasJournal = false;
        await this.em.flush();
      }
    }
    return { deleted: true };
  }

  /** PATCH /journal/ai-optin — flip users.journal_ai_optin (no vedic dependency). */
  async toggleAiOptin(userId: string): Promise<{ journalAiOptin: boolean }> {
    const user = await this.requireUser(userId);
    this.assertPinSet(user);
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

  private assertPinSet(user: User): void {
    if (!user.journalPinHash) {
      throw new AppException('VAL-001', 400, {
        reason: 'journal_pin_required',
      });
    }
  }

  private async requireUser(userId: string): Promise<User> {
    const user = await this.em.findOne(User, { id: userId });
    if (!user || user.deletedAt) {
      throw new UnauthorizedException('No valid JWT token provided');
    }
    return user;
  }

  /** Find-or-create the day's CalendarDay with has_journal=true. */
  private async upsertCalendarDay(
    userId: string,
    day: Date,
  ): Promise<CalendarDay> {
    let calendarDay = await this.em.findOne(CalendarDay, { userId, day });
    if (!calendarDay) {
      calendarDay = this.em.create(
        CalendarDay,
        { userId, day, hasJournal: true },
        { partial: true },
      );
      this.em.persist(calendarDay);
      await this.em.flush();
    } else if (!calendarDay.hasJournal) {
      calendarDay.hasJournal = true;
      await this.em.flush();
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
