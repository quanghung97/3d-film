import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import type {
  PanchangaAspect,
  PanchangaEvent,
} from '@/modules/vedic/interfaces';

import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import { User } from '@/modules/users/entities/user.entity';

import { TRANSIT_NEWS_LATEST_LIMIT } from '../constants';
import { TransitAspectDto } from '../dto';
import {
  ASPECT_SOURCE_PARASHARA_DRISHTI,
  toWesternEquivalentAspectType,
} from '../enums';

/** Combined shape returned by `getLatest` for the home hero. */
export interface TransitNewsResponse {
  events: PanchangaEvent[];
  aspects: TransitAspectDto[];
  asOf: string;
  empty: boolean;
}

/** Event-only filter set for `GET /transit-news/events`. */
export interface TransitNewsEventFilters {
  planets?: string[];
  excludePlanets?: string[];
  eventTypes?: string[];
  from?: string;
  to?: string;
  timezone?: string;
  page?: number;
  limit?: number;
}

/** Aspect-only filter set for `GET /transit-news/aspects`. */
export interface TransitNewsAspectFilters {
  aspectingPlanets?: string[];
  aspectedPlanets?: string[];
  aspectTypes?: string[];
  from?: string;
  to?: string;
  timezone?: string;
  page?: number;
  limit?: number;
}

/** Shape returned by `getEvents`. */
export interface TransitNewsEventsResponse {
  events: PanchangaEvent[];
  asOf: string;
  empty: boolean;
}

/** Shape returned by `getAspects`. */
export interface TransitNewsAspectsResponse {
  aspects: TransitAspectDto[];
  asOf: string;
  empty: boolean;
}

const DEFAULT_LIMIT = 100;

/**
 * F10 transit-news (Wave-2). Reads panchanga Gochara facts DIRECTLY from the
 * vedic partner REST surface on every view — deliberately NO `transit_news`
 * table (no cache, no migration). Exposes two independently-callable reads —
 * `getEvents` (planet Gochara events) and `getAspects` (transit-transit
 * Drishti cycles) — so the mobile client can hit the partner's split
 * `/partner/panchanga/{events,aspects}` surfaces with their own filter sets.
 * `getLatest` composes both for the home hero. The 14-day window
 * `[today-7d, today+7d]` is built in the user's own timezone (unless `from`/`to`
 * are supplied) so news lines up with their local day. A fully empty result is a
 * valid state (`empty: true`), never a thrown error.
 */
@Injectable()
export class TransitNewsService {
  constructor(
    private readonly em: EntityManager,
    private readonly vedicRest: VedicRestClient,
  ) {}

  /**
   * Combined read for the home hero: events + aspects in one payload. Journal
   * mode users still see news (no AUTH gate here). Never throws on an empty payload.
   *
   * Each kind is limited to `TRANSIT_NEWS_LATEST_LIMIT` at the partner query
   * itself, not sliced after the fact: the hero renders that many rows and
   * discards the rest, so fetching a fortnight of them wastes partner quota
   * and payload on every view. The filterable `getEvents`/`getAspects` reads
   * are unaffected and keep their own `limit`.
   */
  async getLatest(userId: string): Promise<TransitNewsResponse> {
    const [events, aspects] = await Promise.all([
      this.getEvents(userId, { limit: TRANSIT_NEWS_LATEST_LIMIT }),
      this.getAspects(userId, { limit: TRANSIT_NEWS_LATEST_LIMIT }),
    ]);
    return {
      events: events.events,
      aspects: aspects.aspects,
      asOf: events.asOf,
      empty: events.empty && aspects.empty,
    };
  }

  /**
   * Event-only read. Forwards the event filter set (`planets` / `excludePlanets`
   * / `eventTypes`) plus optional window overrides to the partner's `events`
   * endpoint. Empty is a valid state. Journal-mode users still see news.
   */
  async getEvents(
    userId: string,
    filters: TransitNewsEventFilters = {},
  ): Promise<TransitNewsEventsResponse> {
    const userTz = await this.resolveTimezone(userId);
    const { from, to, timezone } = this.resolveRange(filters, userTz);
    const asOf = new Date().toISOString();

    const events = await this.vedicRest.getPanchangaEvents({
      from,
      to,
      timezone,
      planets: filters.planets,
      excludePlanets: filters.excludePlanets,
      eventTypes: filters.eventTypes,
      page: filters.page,
      limit: filters.limit ?? DEFAULT_LIMIT,
    });
    return { events, asOf, empty: events.length === 0 };
  }

  /**
   * Aspect-only read. Forwards the aspect filter set (`aspectingPlanets` /
   * `aspectedPlanets` / `aspectTypes`) plus optional window overrides to the
   * partner's `aspects` endpoint. Empty is a valid state. Journal-mode users
   * still see news.
   */
  async getAspects(
    userId: string,
    filters: TransitNewsAspectFilters = {},
  ): Promise<TransitNewsAspectsResponse> {
    const userTz = await this.resolveTimezone(userId);
    const { from, to, timezone } = this.resolveRange(filters, userTz);
    const asOf = new Date().toISOString();

    const aspects = await this.vedicRest.getPanchangaAspects({
      from,
      to,
      timezone,
      aspectingPlanets: filters.aspectingPlanets,
      aspectedPlanets: filters.aspectedPlanets,
      aspectTypes: filters.aspectTypes,
      page: filters.page,
      limit: filters.limit ?? DEFAULT_LIMIT,
    });
    return {
      aspects: aspects.map((aspect) => this.toAspectDto(aspect)),
      asOf,
      empty: aspects.length === 0,
    };
  }

  /**
   * Adds the display-level Western equivalent to a partner Drishti aspect.
   *
   * The derivation lives here rather than in `VedicRestClient`, which is a
   * deliberate passthrough of the partner payload. It is display metadata
   * only — see `WesternEquivalentAspectType`.
   */
  private toAspectDto(aspect: PanchangaAspect): TransitAspectDto {
    return {
      ...aspect,
      westernEquivalentAspectType: toWesternEquivalentAspectType(
        aspect.aspectHouse,
      ),
      aspectSource: ASPECT_SOURCE_PARASHARA_DRISHTI,
    };
  }

  /** User's IANA timezone, falling back to UTC when the user is missing. */
  private async resolveTimezone(userId: string): Promise<string> {
    const user = await this.em.findOne(User, { id: userId });
    return user?.timezone ?? 'UTC';
  }

  /**
   * Resolves the `[from, to)` window + timezone. When `from`/`to` are both
   * supplied they win (mobile-driven custom range, in `timezone` when given);
   * otherwise the 14-day window is built in `timezone` (override or user's).
   */
  private resolveRange(
    filters: { from?: string; to?: string; timezone?: string },
    userTz: string,
  ): { from: string; to: string; timezone: string } {
    const timezone = filters.timezone ?? userTz;
    if (filters.from && filters.to) {
      return { from: filters.from, to: filters.to, timezone };
    }
    const { from, to } = this.buildWindow(timezone);
    return { from, to, timezone };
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
