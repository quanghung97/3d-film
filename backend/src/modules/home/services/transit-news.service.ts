import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type {
  PanchangaAspect,
  PanchangaEvent,
} from '@/modules/vedic/interfaces';

import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import { User } from '@/modules/users/entities/user.entity';

/** Shape returned by `getLatest` — same for every user; empty is OK (not 5xx). */
export interface TransitNewsResponse {
  events: PanchangaEvent[];
  aspects: PanchangaAspect[];
  asOf: string;
  empty: boolean;
}

/**
 * F10 transit-news (Wave-2). Reads panchanga Gochara facts DIRECTLY from the
 * vedic partner REST surface on every view — deliberately NO `transit_news`
 * table (no cache, no migration). The 14-day window `[today-7d, today+7d]` is
 * built in the user's own timezone so news lines up with their local day. A
 * fully empty result is a valid state (`empty: true`), never a thrown error.
 */
@Injectable()
export class TransitNewsService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedicRest: VedicRestClient,
  ) {}

  /**
   * Fetches panchanga events + aspects for the user's 14-day window. Journal-mode
   * users still see news (no AUTH gate here). Never throws on an empty payload.
   */
  async getLatest(userId: string): Promise<TransitNewsResponse> {
    const user = await this.em.findOne(User, { id: userId });
    const timezone = user?.timezone ?? 'UTC';

    const { from, to } = this.buildWindow(timezone);
    const asOf = new Date().toISOString();

    const [events, aspects] = await Promise.all([
      this.vedicRest.getPanchangaEvents({ from, to, timezone }),
      this.vedicRest.getPanchangaAspects({ from, to, timezone }),
    ]);

    const empty = events.length === 0 && aspects.length === 0;
    return { events, aspects, asOf, empty };
  }

  /**
   * Builds `[today-7d, today+7d]` as two ISO timestamps in the user's timezone.
   * `Intl` (no external date lib) yields the user's wall-clock date, then each
   * wall-clock instant is converted to UTC. Does NOT assume `Date` is tz-aware.
   */
  private buildWindow(timezone: string): { from: string; to: string } {
    const now = new Date();
    const local = this.wallClock(now, timezone);

    const startUtc = this.toUtc(
      local.year,
      local.month,
      local.day,
      0,
      0,
      0,
      timezone,
    );
    const endUtc = this.toUtc(
      local.year,
      local.month,
      local.day,
      23,
      59,
      59,
      timezone,
    );

    const from = new Date(startUtc.getTime() - 7 * 86_400_000).toISOString();
    const to = new Date(endUtc.getTime() + 7 * 86_400_000).toISOString();
    return { from, to };
  }

  /** Current wall-clock {year,month,day} in `timezone`, via Intl. */
  private wallClock(
    instant: Date,
    timezone: string,
  ): { year: number; month: number; day: number } {
    const parts = new Intl.DateTimeFormat('en-CA', {
      timeZone: timezone,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour12: false,
    }).formatToParts(instant);
    const get = (t: string): string =>
      parts.find((p) => p.type === t)?.value ?? '0';
    return {
      year: Number(get('year')),
      month: Number(get('month')),
      day: Number(get('day')),
    };
  }

  /** Converts a wall-clock (y,m,d,h,mi,s) in `timezone` to a UTC `Date`. */
  private toUtc(
    year: number,
    month: number,
    day: number,
    hour: number,
    minute: number,
    second: number,
    timezone: string,
  ): Date {
    const guess = Date.UTC(year, month - 1, day, hour, minute, second);
    const offsetMs = this.offsetMs(guess, timezone);
    return new Date(guess - offsetMs);
  }

  /** Milliseconds offset (UTC − local) for `instant` in `timezone`. */
  private offsetMs(instant: number, timezone: string): number {
    const parts = new Intl.DateTimeFormat('en-US', {
      timeZone: timezone,
      timeZoneName: 'shortOffset',
      hour12: false,
    }).formatToParts(instant);
    const name = parts.find((p) => p.type === 'timeZoneName')?.value ?? 'GMT';
    const match = name.match(/GMT([+-])(\d{1,2})(?::(\d{2}))?/);
    if (!match) return 0;
    const sign = match[1] === '-' ? -1 : 1;
    const hours = Number(match[2]);
    const minutes = Number(match[3] ?? 0);
    return sign * (hours * 60 + minutes) * 60_000;
  }
}
