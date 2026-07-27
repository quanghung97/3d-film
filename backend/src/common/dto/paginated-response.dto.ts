/**
 * Pagination envelopes. Plain classes, no decorators — same style as ResponseDto.
 * Built by the helpers in `@common/helpers` (paginate / paginateByCursor).
 */

/** Meta for offset pagination. */
export class PaginationMeta {
  page: number;
  limit: number;
  total: number;
  totalPages: number;
  hasNextPage: boolean;
  hasPrevPage: boolean;

  constructor(page: number, limit: number, total: number) {
    this.page = page;
    this.limit = limit;
    this.total = total;
    this.totalPages = limit > 0 ? Math.ceil(total / limit) : 0;
    this.hasNextPage = page < this.totalPages;
    this.hasPrevPage = page > 1;
  }
}

/** Meta for cursor (keyset) pagination. `total` is absent when count is skipped. */
export class CursorMeta {
  limit: number;
  total?: number;
  startCursor: string | null;
  endCursor: string | null;
  hasNextPage: boolean;
  hasPrevPage: boolean;

  constructor(params: {
    limit: number;
    total?: number;
    startCursor: string | null;
    endCursor: string | null;
    hasNextPage: boolean;
    hasPrevPage: boolean;
  }) {
    this.limit = params.limit;
    this.total = params.total;
    this.startCursor = params.startCursor;
    this.endCursor = params.endCursor;
    this.hasNextPage = params.hasNextPage;
    this.hasPrevPage = params.hasPrevPage;
  }
}

/** List response envelope returned by both pagination helpers. */
export class PaginatedResponseDto<T> {
  data: T[];
  meta: PaginationMeta | CursorMeta;

  constructor(data: T[], meta: PaginationMeta | CursorMeta) {
    this.data = data;
    this.meta = meta;
  }
}
