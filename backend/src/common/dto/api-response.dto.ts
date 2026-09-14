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
    fields: Record<string, string[]>;
  };
};
