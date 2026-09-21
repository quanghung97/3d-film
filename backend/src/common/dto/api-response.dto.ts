import type { CursorMeta, PaginationMeta } from './paginated-response.dto';

/** Shared JSON response body for all first-party application API routes. */
export type ApiResponse<T> = {
  success: true;
  message: string;
  data: T | null;
  meta?: PaginationMeta | CursorMeta;
};

/** Shared JSON error body for first-party application API routes. */
export type ApiErrorResponse = {
  success: false;
  message: string;
  data: null;
  error: {
    code: string;
    /** Per-field validation messages. Keyed by request field name. */
    fields: Record<string, string[]>;
    /**
     * Machine-readable values the error code implies — e.g. AUTH-004 carries
     * `lockedUntil` so a client can render a countdown without parsing the
     * localized message. Absent when the exception carried no args.
     *
     * Kept separate from `fields`, which is typed as `Record<string,
     * string[]>` on both sides (see mobile `api_response.dart`); putting a
     * scalar there would break the client's parser.
     */
    meta?: Record<string, unknown>;
  };
};
