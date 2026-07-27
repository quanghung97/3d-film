import type {
  EntityManager,
  EntityName,
  FilterQuery,
  FindOptions,
  OrderDefinition,
} from '@mikro-orm/postgresql';

import type { CursorQueryDto, PaginationQueryDto } from '../dto/index';
import { CursorMeta, PaginatedResponseDto, PaginationMeta } from '../dto/index';

/** Subset of FindOptions a caller may pass through to shape the query. */
type QueryShape<T> = {
  orderBy?: OrderDefinition<T>;
  populate?: FindOptions<T>['populate'];
  fields?: FindOptions<T>['fields'];
};

/**
 * Offset pagination via `em.findAndCount`. Bounded by `query.limit` (capped at
 * MAX_PAGE_SIZE by PaginationQueryDto) and ordered deterministically — without a
 * unique tiebreaker, pages overlap or skip rows. Caller-supplied `orderBy`/`fields`/
 * `populate` win; ensure the filtered/sorted columns are indexed.
 */
export async function paginate<T extends object>(
  em: EntityManager,
  entity: EntityName<T>,
  where: FilterQuery<T>,
  query: PaginationQueryDto,
  options: QueryShape<T> = {},
): Promise<PaginatedResponseDto<T>> {
  // findAndCount types `where` as FilterQuery<NoInfer<T>>; our T is already fixed
  // by the caller, so the cast is sound and only satisfies the NoInfer wrapper.
  const [rows, total] = await em.findAndCount(
    entity,
    where as FilterQuery<NoInfer<T>>,
    {
      limit: query.limit,
      offset: query.offset,
      orderBy:
        options.orderBy ??
        ({ createdAt: 'DESC', id: 'ASC' } as OrderDefinition<T>),
      populate: options.populate,
      fields: options.fields,
    },
  );

  return new PaginatedResponseDto<T>(
    rows,
    new PaginationMeta(query.page, query.limit, total),
  );
}

/**
 * Cursor (keyset) pagination via `em.findByCursor` — for infinite-scroll and large
 * tables where deep OFFSET is expensive. `orderBy` is REQUIRED by MikroORM. Count is
 * skipped by default (`includeCount: false`) to save a query; opt in when the client
 * needs a total.
 */
export async function paginateByCursor<T extends object>(
  em: EntityManager,
  entity: EntityName<T>,
  where: FilterQuery<T>,
  query: CursorQueryDto,
  options: QueryShape<T> & {
    orderBy: OrderDefinition<T>;
    includeCount?: boolean;
  },
): Promise<PaginatedResponseDto<T>> {
  const cursor = await em.findByCursor(entity, {
    where,
    first: query.limit,
    after: query.after,
    before: query.before,
    orderBy: options.orderBy,
    includeCount: options.includeCount ?? false,
    populate: options.populate,
    fields: options.fields,
  });

  return new PaginatedResponseDto<T>(
    cursor.items,
    new CursorMeta({
      limit: query.limit,
      total: cursor.totalCount,
      startCursor: cursor.startCursor,
      endCursor: cursor.endCursor,
      hasNextPage: cursor.hasNextPage,
      hasPrevPage: cursor.hasPrevPage,
    }),
  );
}
