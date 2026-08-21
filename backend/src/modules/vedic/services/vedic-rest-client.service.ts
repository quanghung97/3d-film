import { Inject, Injectable } from '@nestjs/common';
import type { AppConfig } from '../../../config/app.config';
import type {
  CreateChartDto,
  CreateChartResult,
  CreateCompatibilityDto,
  CreateCompatibilityResult,
  FindOrCreateCustomerDto,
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

  constructor(@Inject('APP_CONFIG') config: AppConfig) {
    this.baseUrl = config.vedic.restBaseUrl;
    this.apiKey = config.vedic.partnerApiKey;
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

  /** POST /partner/compatibility → { id, result } — two persisted chart ids. */
  async createCompatibility(
    dto: CreateCompatibilityDto,
  ): Promise<CreateCompatibilityResult> {
    const json = await this.post<{ id: string; result: unknown }>(
      '/partner/compatibility',
      dto,
    );
    return { compatibilityId: json.id, result: json.result };
  }

  /**
   * GET /partner/customers/:id → true (200) / false (404) — used by
   * `identity`'s `CustomerChartResolverService` to verify a cached
   * `customerId` is still valid before trusting it (self-heal pattern, see
   * backend/docs/vedic-partner-rest-api.md §4.1). A 404 here is an expected
   * "gone" signal, not an error — only other non-2xx statuses throw.
   */
  async customerExists(customerId: string): Promise<boolean> {
    const res = await fetch(`${this.baseUrl}/partner/customers/${customerId}`, {
      headers: { Authorization: `Bearer ${this.apiKey}` },
    });
    if (res.status === 404) {
      return false;
    }
    if (!res.ok) {
      throw await this.toError(res);
    }
    return true;
  }

  private async post<T>(path: string, body: unknown): Promise<T> {
    const res = await fetch(`${this.baseUrl}${path}`, {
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
