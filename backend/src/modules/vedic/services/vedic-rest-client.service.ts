import { Inject, Injectable } from '@nestjs/common';
import type { AppConfig } from '../../../config/app.config';
import type {
  CreateChartDto,
  CreateChartResult,
  ComputePratyantardashaInput,
  PratyantardashaResult,
  CreateCompatibilityDto,
  CreateCompatibilityResult,
  FindOrCreateCustomerDto,
  GetDashaTimelineDto,
  DashaTimelineResult,
  PanchangaAspect,
  PanchangaAspectsQuery,
  PanchangaEvent,
  PanchangaEventsQuery,
  VedicTip,
  BasicInfoCatalog,
  BasicInfoItem,
  BasicInfoLanguage,
  BasicInfoMansion,
  BasicInfoMode,
  BasicInfoPlanetId,
  BasicInfoQuery,
  CalculateNumerologyInput,
  NumerologyResult,
} from '../interfaces';

/**
 * Thrown when `/api/v1/partner/*` responds non-2xx. core-vedic's global
 * exception filter emits one stable JSON envelope — `{ error, code, details? }`
 * — on every failure (see backend/docs/vedic-partner-rest-api.md §2).
 * `status`/`code` are exposed as properties (not embedded in the message
 * string) so callers can branch on them, e.g. `code === 'QUOTA-001'` for
 * rate limiting, without parsing text.
 */
export class VedicRestError extends Error {
  readonly status: number;
  readonly code?: string;
  readonly details?: unknown;

  constructor(
    message: string,
    status: number,
    code?: string,
    details?: unknown,
  ) {
    super(message);
    this.name = 'VedicRestError';
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

/**
 * Plain-`fetch` client for the `/api/v1/partner/*` REST surface on
 * core-vedic/backend — not covered by public-vedic-sdk (SDK only wraps the
 * gRPC `InterpretationChatService`). See
 * backend/docs/vedic-partner-rest-api.md for the full endpoint reference.
 */
@Injectable()
export class VedicRestClient {
  private readonly baseUrl: string;
  private readonly apiKey: string;
  private readonly timeoutMs: number;

  constructor(@Inject('APP_CONFIG') config: AppConfig) {
    this.baseUrl = config.vedic.restBaseUrl;
    this.apiKey = config.vedic.partnerApiKey;
    this.timeoutMs = config.vedic.restTimeoutMs;
  }

  /** POST /partner/customers → { id } — find-or-create, scoped to the calling key. */
  async findOrCreateCustomer(dto: FindOrCreateCustomerDto): Promise<string> {
    const json = await this.post<{ id: string }>('/partner/customers', {
      ...dto,
      gender: dto.gender ?? 'other',
    });
    return json.id;
  }

  /** POST /partner/charts → { id, result } — birth data + a persisted customerId. */
  async createChart(dto: CreateChartDto): Promise<CreateChartResult> {
    return this.post<CreateChartResult>('/partner/charts', dto);
  }

  /** Compute localized numerology directly, with an optional name. */
  async calculateNumerology(
    dto: CalculateNumerologyInput,
  ): Promise<NumerologyResult> {
    return this.post<NumerologyResult>('/partner/numerology', dto);
  }

  /** GET /partner/charts/:id → the complete saved partner chart and signatures. */
  async getChart(chartId: string): Promise<CreateChartResult> {
    return this.get<CreateChartResult>(
      `/partner/charts/${encodeURIComponent(chartId)}`,
      {},
    );
  }

  /** Recompose Core's saved signatures while preserving chart ID and mode. */
  async refreshChartSignatures(chartId: string): Promise<CreateChartResult> {
    return this.post<CreateChartResult>(
      `/partner/charts/${encodeURIComponent(chartId)}/signatures/refresh`,
      {},
    );
  }

  /** Compute tier-3 periods on demand using an Antardasha from a saved chart. */
  async computePratyantardasha(
    dto: ComputePratyantardashaInput,
  ): Promise<PratyantardashaResult> {
    return this.post<PratyantardashaResult>(
      '/partner/dasha/pratyantardasha',
      dto,
    );
  }

  /** Mode-specific partner catalog; omitted mode preserves the legacy Vedic call. */
  async getVedicTips(
    language: string,
    mode?: BasicInfoMode,
  ): Promise<VedicTip[]> {
    const catalog = await this.get<{ tips: VedicTip[] }>(
      '/partner/vedic-tips',
      { mode },
      language,
    );
    return catalog.tips;
  }

  async getBasicHouses(
    query: BasicInfoQuery<number>,
    language: BasicInfoLanguage,
  ): Promise<BasicInfoCatalog<BasicInfoItem<number>>> {
    return this.get(
      '/partner/basic-info/houses',
      { mode: query.mode, ids: query.ids?.join(',') },
      language,
    );
  }

  async getBasicSigns(
    query: BasicInfoQuery<number>,
    language: BasicInfoLanguage,
  ): Promise<BasicInfoCatalog<BasicInfoItem<number>>> {
    return this.get(
      '/partner/basic-info/signs',
      { mode: query.mode, ids: query.ids?.join(',') },
      language,
    );
  }

  async getBasicPlanets(
    query: BasicInfoQuery<BasicInfoPlanetId>,
    language: BasicInfoLanguage,
  ): Promise<BasicInfoCatalog<BasicInfoItem<BasicInfoPlanetId>>> {
    return this.get(
      '/partner/basic-info/planets',
      { mode: query.mode, ids: query.ids?.join(',') },
      language,
    );
  }

  async getBasicMansions(
    query: BasicInfoQuery<number>,
    language: BasicInfoLanguage,
  ): Promise<BasicInfoCatalog<BasicInfoMansion>> {
    return this.get(
      '/partner/basic-info/mansions',
      { mode: query.mode, ids: query.ids?.join(',') },
      language,
    );
  }

  /** POST /partner/compatibility → { id, result } — two persisted chart ids. */
  async createCompatibility(
    dto: CreateCompatibilityDto,
  ): Promise<CreateCompatibilityResult> {
    const json = await this.post<{
      id: string;
      partnerBChartId?: string;
      result: unknown;
    }>('/partner/compatibility', dto);
    return {
      compatibilityId: json.id,
      partnerBChartId: json.partnerBChartId,
      result: json.result,
    };
  }

  /**
   * POST /partner/compatibility/dasha-timeline → ephemeral merged A/B dasha
   * timeline (chart-id-only, no inline birth). Both chart ids must be
   * pre-persisted — caller passes the `partnerB` inline birth through
   * `createChart` first to obtain a chart id.
   */
  async getDashaTimeline(
    dto: GetDashaTimelineDto,
  ): Promise<DashaTimelineResult> {
    return this.post<DashaTimelineResult>(
      '/partner/compatibility/dasha-timeline',
      dto,
    );
  }

  /**
   * GET /partner/customers/:id → true (200) / false (404) — used by
   * `identity`'s `CustomerChartResolverService` to verify a cached
   * `customerId` is still valid before trusting it (self-heal pattern, see
   * backend/docs/vedic-partner-rest-api.md §4.1). A 404 here is an expected
   * "gone" signal, not an error — only other non-2xx statuses throw.
   */
  async customerExists(customerId: string): Promise<boolean> {
    const res = await this.doFetch(
      `${this.baseUrl}/partner/customers/${customerId}`,
      { headers: { Authorization: `Bearer ${this.apiKey}` } },
    );
    if (res.status === 404) {
      return false;
    }
    if (!res.ok) {
      throw await this.toError(res);
    }
    return true;
  }

  /**
   * GET /partner/panchanga/events — daily Gochara transit facts for a
   * time-range. `limit` defaults to 100 (max) for news fetching; a 14-day
   * window can't trip the server's 180-day `VAL-005` cap, so it isn't
   * special-cased. Non-2xx → `VedicRestError`. Returns the `data` array
   * from the `{ data, meta }` JSON envelope.
   */
  async getPanchangaEvents(q: PanchangaEventsQuery): Promise<PanchangaEvent[]> {
    const json = await this.get<{ data: PanchangaEvent[] }>(
      '/partner/panchanga/events',
      {
        from: q.from,
        to: q.to,
        timezone: q.timezone,
        mode: q.mode,
        planets: q.planets?.join(','),
        excludePlanets: q.excludePlanets?.join(','),
        eventTypes: q.eventTypes?.join(','),
        page: q.page ?? 1,
        limit: q.limit ?? 100,
      },
    );
    return json.data;
  }

  /**
   * GET /partner/panchanga/aspects — transit-transit Drishti aspect cycles for
   * a time-range. Same query/contract as `getPanchangaEvents`; returns the
   * `data` array from the `{ data, meta }` JSON envelope.
   */
  async getPanchangaAspects(
    q: PanchangaAspectsQuery,
  ): Promise<PanchangaAspect[]> {
    const json = await this.get<{ data: PanchangaAspect[] }>(
      '/partner/panchanga/aspects',
      {
        from: q.from,
        to: q.to,
        timezone: q.timezone,
        mode: q.mode,
        aspectingPlanets: q.aspectingPlanets?.join(','),
        aspectedPlanets: q.aspectedPlanets?.join(','),
        aspectTypes: q.aspectTypes?.join(','),
        page: q.page ?? 1,
        limit: q.limit ?? 100,
      },
    );
    return json.data;
  }

  /** GET with query-string building + the shared 2xx/`VedicRestError` contract. */
  private async get<T>(
    path: string,
    query: Record<string, string | number | undefined>,
    language?: string,
  ): Promise<T> {
    const params = new URLSearchParams();
    for (const [key, value] of Object.entries(query)) {
      if (value !== undefined && value !== '') {
        params.set(key, String(value));
      }
    }
    const res = await this.doFetch(
      `${this.baseUrl}${path}${params.size ? `?${params.toString()}` : ''}`,
      {
        headers: {
          Authorization: `Bearer ${this.apiKey}`,
          ...(language ? { 'Accept-Language': language } : {}),
        },
      },
    );
    if (!res.ok) {
      throw await this.toError(res);
    }
    return res.json() as Promise<T>;
  }

  private async post<T>(path: string, body: unknown): Promise<T> {
    const res = await this.doFetch(`${this.baseUrl}${path}`, {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${this.apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(body),
    });
    if (!res.ok) {
      throw await this.toError(res);
    }
    return res.json() as Promise<T>;
  }

  /**
   * HIGH-25: every `fetch` on this synchronous request-response client
   * carries an explicit per-call deadline (`config.vedic.restTimeoutMs`) —
   * previously none of `get`/`post`/`customerExists` had a timeout at all, so
   * a stalled core-vedic REST call could hang the caller's HTTP request
   * indefinitely. An expired `AbortSignal.timeout()` rejects `fetch` with a
   * `TimeoutError` DOMException, normalized here into the same
   * `VedicRestError` shape every other failure of this client already throws
   * (504, so it reads as a gateway timeout rather than a generic 500).
   */
  private async doFetch(url: string, init: RequestInit): Promise<Response> {
    try {
      return await fetch(url, {
        ...init,
        signal: AbortSignal.timeout(this.timeoutMs),
      });
    } catch (e) {
      if (e instanceof Error && e.name === 'TimeoutError') {
        throw new VedicRestError(
          `core-vedic REST call timed out after ${this.timeoutMs}ms`,
          504,
        );
      }
      throw new VedicRestError(
        `core-vedic REST call failed: ${e instanceof Error ? e.message : String(e)}`,
        503,
      );
    }
  }

  /** Parses core-vedic's `{ error, code, details? }` envelope when present. */
  private async toError(res: Response): Promise<VedicRestError> {
    const text = await res.text();
    try {
      const body = JSON.parse(text) as {
        error?: string;
        code?: string;
        details?: unknown;
      };
      return new VedicRestError(
        body.error ?? `${res.status} ${text}`,
        res.status,
        body.code,
        body.details,
      );
    } catch {
      return new VedicRestError(`${res.status} ${text}`, res.status);
    }
  }
}
