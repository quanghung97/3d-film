import { HttpStatus, Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { AppException } from '@common/exceptions';
import type {
  PanchangaAspect,
  PanchangaEvent,
} from '@/modules/vedic/interfaces';

import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';
import { ConversationMode } from '@/modules/conversation/enums';
import { User } from '@/modules/users/entities/user.entity';

import {
  TRANSIT_NEWS_CACHE_MAX_ENTRIES,
  TRANSIT_NEWS_CACHE_TTL_MS,
  TRANSIT_NEWS_LATEST_LIMIT,
  TRANSIT_NEWS_STALE_TTL_MS,
} from '../constants';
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
  mode?: ConversationMode;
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
  mode?: ConversationMode;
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
 * One cached partner payload. `fetchedAt` drives both the freshness check
 * (`TRANSIT_NEWS_CACHE_TTL_MS`) and stale retention
 * (`TRANSIT_NEWS_STALE_TTL_MS`); `inFlight` holds the pending promise so
 * simultaneous first views share a single partner call instead of each
 * starting their own.
 */
interface CacheEntry<T> {
  value?: T;
  fetchedAt: number;
  inFlight?: Promise<T>;
}

interface TransitReader {
  timezone: string;
  mode: ConversationMode;
}

interface TransitRange {
  from: string;
  to: string;
  timezone: string;
}

/**
 * F10 transit-news (Wave-2). Reads panchanga Gochara facts DIRECTLY from the
 * vedic partner REST surface on every view — deliberately NO `transit_news`
 * table (no cache, no migration). Exposes two independently-callable reads —
 * `getEvents` (planet Gochara events) and `getAspects` (transit-transit
 * Drishti cycles) — so the mobile client can hit the partner's split
 * `/partner/panchanga/{events,aspects}` surfaces with their own filter sets.
 * `getLatest` composes both for the home hero. Western latest reads only the
 * current local day; Vedic latest keeps the existing 14-day window. Both use
 * the user's timezone. The filterable reads keep their existing window unless
 * `from`/`to` are supplied. A fully empty result is a valid state
 * (`empty: true`), never a thrown error.
 *
 * Partner reads are memoized in-process (see `fetchCached`). There is still no
 * `transit_news` table — the original "no migration" decision stands — but the
 * partner surface is slow and erratic (the same `aspects` query has answered in
 * 1.5s and in 23.7s minutes apart) while every call is bounded by
 * `VEDIC_REST_TIMEOUT_MS`, so an uncached second view could time out where the
 * first succeeded. The facts are deterministic for a given window, so caching
 * them for the day is free correctness-wise and removes the failure mode.
 */
@Injectable()
export class TransitNewsService {
  /**
   * Per-instance memo of partner payloads, keyed by the full query
   * (`kind|from|to|timezone|mode|filters`). Per-instance rather than shared: the
   * payload is small, deterministic, and cheap to re-derive, so a cold replica
   * costs one slow call rather than requiring new infrastructure.
   */
  private readonly cache = new Map<string, CacheEntry<unknown>>();

  constructor(
    private readonly em: EntityManager,
    private readonly vedicRest: VedicRestClient,
    @InjectPinoLogger(TransitNewsService.name)
    private readonly logger: PinoLogger,
  ) {}

  /**
   * Combined read for the home hero: events + aspects in one payload. Journal
   * mode users still see news (no AUTH gate here). Never throws on an empty payload.
   *
   * Each kind targets `TRANSIT_NEWS_LATEST_LIMIT` non-Moon rows. Moon events
   * and Moon-involved aspects are excluded; sparse partner data stays sparse.
   * The filterable `getEvents`/`getAspects` reads are unaffected and keep their
   * own `limit`.
   */
  async getLatest(
    userId: string,
    mode?: ConversationMode,
  ): Promise<TransitNewsResponse> {
    const reader = await this.resolveReader(userId);
    const effectiveMode = mode ?? reader.mode;
    const range = this.buildLatestRange(effectiveMode, reader.timezone);
    const [events, aspects] = await Promise.all([
      this.readEvents(
        userId,
        {
          limit: TRANSIT_NEWS_LATEST_LIMIT,
          mode: effectiveMode,
          excludePlanets: ['Moon'],
        },
        reader,
        range,
      ),
      this.readAspects(
        userId,
        { limit: TRANSIT_NEWS_LATEST_LIMIT, mode: effectiveMode },
        reader,
        range,
      ),
    ]);

    const visibleEvents = this.selectLatestEvents(events.events);
    let visibleAspects = this.selectLatestAspects(aspects.aspects);
    if (visibleAspects.length < TRANSIT_NEWS_LATEST_LIMIT) {
      try {
        const additionalAspects = await this.readAspects(
          userId,
          { limit: TRANSIT_NEWS_LATEST_LIMIT * 2, mode: effectiveMode },
          reader,
          range,
        );
        visibleAspects = this.selectLatestAspects([
          ...aspects.aspects,
          ...additionalAspects.aspects,
        ]);
      } catch (error) {
        this.logger.warn(
          { err: error },
          'optional transit aspects unavailable; keeping available aspects',
        );
      }
    }

    return {
      events: visibleEvents,
      aspects: visibleAspects,
      asOf: events.asOf,
      empty: visibleEvents.length === 0 && visibleAspects.length === 0,
    };
  }

  /** Exclude Moon events, then cap the remaining rows for the hero. */
  private selectLatestEvents(events: PanchangaEvent[]): PanchangaEvent[] {
    const unique = new Map<string, PanchangaEvent>();
    for (const event of events) {
      unique.set(event.id, event);
    }
    return Array.from(unique.values())
      .filter((event) => event.planet !== 'Moon')
      .slice(0, TRANSIT_NEWS_LATEST_LIMIT);
  }

  /** Exclude Moon-involved aspects, then cap the remaining rows for the hero. */
  private selectLatestAspects(aspects: TransitAspectDto[]): TransitAspectDto[] {
    const unique = new Map<string, TransitAspectDto>();
    for (const aspect of aspects) {
      unique.set(
        `${aspect.pairKey}|${aspect.exactAtUtc}|${aspect.aspectingPlanet}|${aspect.aspectedPlanet}`,
        aspect,
      );
    }
    const isMoonAspect = (aspect: TransitAspectDto): boolean =>
      aspect.aspectingPlanet === 'Moon' || aspect.aspectedPlanet === 'Moon';
    return Array.from(unique.values())
      .filter((aspect) => !isMoonAspect(aspect))
      .slice(0, TRANSIT_NEWS_LATEST_LIMIT);
  }

  /**
   * Event-only read. Forwards the event filter set (`planets` / `excludePlanets`
   * / `eventTypes`) plus optional window overrides to the partner's `events`
   * endpoint. Empty is a valid state. Journal-mode users still see news.
   *
   * `mode` rides INSIDE the query object on purpose: `cacheKey()` serializes
   * every defined entry, so the reader's vocabulary is part of the key and a
   * western user can never be served the vedic projection of the same window.
   */
  async getEvents(
    userId: string,
    filters: TransitNewsEventFilters = {},
  ): Promise<TransitNewsEventsResponse> {
    const reader = await this.resolveReader(userId);
    return this.readEvents(userId, filters, reader);
  }

  private async readEvents(
    userId: string,
    filters: TransitNewsEventFilters,
    reader: TransitReader,
    range?: TransitRange,
  ): Promise<TransitNewsEventsResponse> {
    const { from, to, timezone } =
      range ?? this.resolveRange(filters, reader.timezone);
    const asOf = new Date().toISOString();

    const query = {
      from,
      to,
      timezone,
      mode: filters.mode ?? reader.mode,
      planets: filters.planets,
      excludePlanets: filters.excludePlanets,
      eventTypes: filters.eventTypes,
      page: filters.page,
      limit: filters.limit ?? DEFAULT_LIMIT,
    };
    const events = await this.fetchCached('events', query, () =>
      this.vedicRest.getPanchangaEvents(query),
    );
    return { events, asOf, empty: events.length === 0 };
  }

  /**
   * Aspect-only read. Forwards the aspect filter set (`aspectingPlanets` /
   * `aspectedPlanets` / `aspectTypes`) plus optional window overrides to the
   * partner's `aspects` endpoint. Empty is a valid state. Journal-mode users
   * still see news. `mode` sits inside the query object for the same cache-key
   * reason as `getEvents`.
   */
  async getAspects(
    userId: string,
    filters: TransitNewsAspectFilters = {},
  ): Promise<TransitNewsAspectsResponse> {
    const reader = await this.resolveReader(userId);
    return this.readAspects(userId, filters, reader);
  }

  private async readAspects(
    userId: string,
    filters: TransitNewsAspectFilters,
    reader: TransitReader,
    range?: TransitRange,
  ): Promise<TransitNewsAspectsResponse> {
    const { from, to, timezone } =
      range ?? this.resolveRange(filters, reader.timezone);
    const asOf = new Date().toISOString();

    const query = {
      from,
      to,
      timezone,
      mode: filters.mode ?? reader.mode,
      aspectingPlanets: filters.aspectingPlanets,
      aspectedPlanets: filters.aspectedPlanets,
      aspectTypes: filters.aspectTypes,
      page: filters.page,
      limit: filters.limit ?? DEFAULT_LIMIT,
    };
    const aspects = await this.fetchCached('aspects', query, () =>
      this.vedicRest.getPanchangaAspects(query),
    );
    return {
      aspects: aspects.map((aspect) => this.toAspectDto(aspect)),
      asOf,
      empty: aspects.length === 0,
    };
  }

  /**
   * Memoizes one partner read for the rest of the local day.
   *
   * Order of preference: a FRESH entry, then the in-flight promise of a call
   * someone else already started, then a live call, then — only if that call
   * fails — a STALE entry. Panchanga for a past window does not change, so
   * yesterday's answer is a far better response than a 5xx; the entry is only
   * abandoned once it ages past `TRANSIT_NEWS_STALE_TTL_MS`.
   *
   * A failure is never cached: `inFlight` is cleared on rejection so the next
   * view retries the partner rather than inheriting the error.
   */
  private async fetchCached<T>(
    kind: string,
    query: Record<string, unknown>,
    fetch: () => Promise<T>,
  ): Promise<T> {
    const key = this.cacheKey(kind, query);
    const now = Date.now();
    const entry = this.cache.get(key) as CacheEntry<T> | undefined;

    if (
      entry?.value !== undefined &&
      now - entry.fetchedAt < TRANSIT_NEWS_CACHE_TTL_MS
    ) {
      return entry.value;
    }
    if (entry?.inFlight) {
      return entry.inFlight;
    }

    const inFlight = fetch();
    this.cache.set(key, { ...entry, inFlight } as CacheEntry<unknown>);

    try {
      const value = await inFlight;
      // Delete-then-set so the key moves to the back of the insertion order,
      // which is what `evictOverflow` treats as "most recently refreshed".
      this.cache.delete(key);
      this.cache.set(key, {
        value,
        fetchedAt: Date.now(),
      });
      this.evictOverflow();
      return value;
    } catch (error) {
      // Drop only the pending call, keeping any stale value as cover.
      this.cache.set(key, {
        value: entry?.value,
        fetchedAt: entry?.fetchedAt ?? 0,
      });

      if (
        entry?.value !== undefined &&
        Date.now() - entry.fetchedAt < TRANSIT_NEWS_STALE_TTL_MS
      ) {
        this.logger.warn(
          { err: error, kind, ageMs: Date.now() - entry.fetchedAt },
          'panchanga partner read failed; serving stale transit-news',
        );
        return entry.value;
      }
      if (entry?.value !== undefined) {
        this.cache.delete(key);
      }
      throw this.toUpstreamUnavailable(error, kind);
    }
  }

  /**
   * Translates a partner failure into the catalog's `AI-001` (503).
   *
   * `VedicRestClient` throws a plain `VedicRestError`, which is not an
   * `HttpException` — so `AllExceptionsFilter` scrubbed it to `SRV-001`/500 and
   * the client was told "the server broke" when the truth was "the vedic engine
   * did not answer in time". `AI-001` is the existing catalog entry for exactly
   * that (see `docs/srs/08-error-catalog.md`), already has en/vi copy, and
   * mobile's `AppErrorCodeConstants.isServerFailure` already handles it.
   *
   * An `AppException` thrown further down (there are none today) is passed
   * through untouched rather than relabelled.
   */
  private toUpstreamUnavailable(error: unknown, kind: string): unknown {
    if (error instanceof AppException) {
      return error;
    }
    this.logger.error(
      { err: error, kind },
      'panchanga partner read failed with no cached cover',
    );
    return new AppException('AI-001', HttpStatus.SERVICE_UNAVAILABLE);
  }

  /**
   * Stable key over the full partner query. `JSON.stringify` of sorted entries
   * keeps two equal filter sets on one key regardless of property order, and
   * `from`/`to` carry the local date, so a day rollover is a new key.
   */
  private cacheKey(kind: string, query: Record<string, unknown>): string {
    const normalized = Object.entries(query)
      .filter(([, value]) => value !== undefined)
      .sort(([a], [b]) => a.localeCompare(b));
    return `${kind}|${JSON.stringify(normalized)}`;
  }

  /**
   * Bounds memory: the hero read collapses to one key per (timezone, day), but
   * the filterable browse reads are caller-driven, so evict oldest-first once
   * the map exceeds `TRANSIT_NEWS_CACHE_MAX_ENTRIES`. `Map` preserves insertion
   * order, and every completed fetch re-`set`s its key, so the front of the map
   * is the least recently refreshed.
   */
  private evictOverflow(): void {
    while (this.cache.size > TRANSIT_NEWS_CACHE_MAX_ENTRIES) {
      const oldest = this.cache.keys().next();
      if (oldest.done) return;
      this.cache.delete(oldest.value);
    }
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

  /**
   * The reader's own tz + vocabulary mode, from ONE user load — `timezone` and
   * `mode` are read off the same row rather than costing a second query.
   * Missing user → UTC + western, matching the mobile default.
   */
  private async resolveReader(userId: string): Promise<TransitReader> {
    const user = await this.em.findOne(User, { id: userId });
    return {
      timezone: user?.timezone ?? 'UTC',
      mode: user?.conversationMode ?? ConversationMode.WESTERN,
    };
  }

  /**
   * Resolves the `[from, to)` window + timezone. When `from`/`to` are both
   * supplied they win (mobile-driven custom range, in `timezone` when given);
   * otherwise the 14-day window is built in `timezone` (override or user's).
   */
  private resolveRange(
    filters: { from?: string; to?: string; timezone?: string },
    userTz: string,
  ): TransitRange {
    const timezone = filters.timezone ?? userTz;
    if (filters.from && filters.to) {
      return { from: filters.from, to: filters.to, timezone };
    }
    const { from, to } = this.buildWindow(timezone);
    return { from, to, timezone };
  }

  /**
   * Builds the existing `[today-7d, today+7d]` window as ISO timestamps in
   * the user's timezone.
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

  /** Western latest is scoped to the current local day, with an exclusive end. */
  private buildLatestRange(
    mode: ConversationMode,
    timezone: string,
  ): TransitRange {
    if (mode !== ConversationMode.WESTERN) {
      return { ...this.buildWindow(timezone), timezone };
    }

    const local = this.wallClock(new Date(), timezone);
    const nextDay = new Date(
      Date.UTC(local.year, local.month - 1, local.day + 1),
    );
    const from = this.toUtc(
      local.year,
      local.month,
      local.day,
      0,
      0,
      0,
      timezone,
    );
    const to = this.toUtc(
      nextDay.getUTCFullYear(),
      nextDay.getUTCMonth() + 1,
      nextDay.getUTCDate(),
      0,
      0,
      0,
      timezone,
    );
    return { from: from.toISOString(), to: to.toISOString(), timezone };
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
