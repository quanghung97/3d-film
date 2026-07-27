// @ts-nocheck
import 'reflect-metadata';

import { jest } from '@jest/globals';
import type { EntityManager } from '@mikro-orm/postgresql';

import {
  PaginationQueryDto,
  CursorQueryDto,
  PaginationMeta,
  CursorMeta,
} from '@common/dto';
import { paginate, paginateByCursor } from '@common/helpers';

// A throwaway entity stand-in; the helpers are generic and never inspect it.
class Thing {
  id!: string;
}

function makeQuery(page: number, limit: number): PaginationQueryDto {
  const q = new PaginationQueryDto();
  q.page = page;
  q.limit = limit;
  return q;
}

describe('paginate (offset)', () => {
  it('maps rows + computes meta and passes limit/offset/orderBy', async () => {
    const rows = [{ id: 'a' }, { id: 'b' }];
    const findAndCount = jest
      .fn<(...args: any[]) => Promise<any>>()
      .mockResolvedValue([rows, 25]);
    const em = { findAndCount } as unknown as EntityManager;

    const result = await paginate(em, Thing, {}, makeQuery(2, 10));

    expect(result.data).toBe(rows);
    expect(result.meta).toBeInstanceOf(PaginationMeta);
    const meta = result.meta as PaginationMeta;
    expect(meta).toMatchObject({
      page: 2,
      limit: 10,
      total: 25,
      totalPages: 3,
      hasNextPage: true,
      hasPrevPage: true,
    });

    expect(findAndCount).toHaveBeenCalledWith(
      Thing,
      {},
      expect.objectContaining({ limit: 10, offset: 10 }),
    );
    // a deterministic default order must be supplied
    const opts = findAndCount.mock.calls[0][2];
    expect(opts.orderBy).toBeDefined();
  });

  it('flags first/last page boundaries', async () => {
    const findAndCount = jest
      .fn<(...args: any[]) => Promise<any>>()
      .mockResolvedValue([[], 5]);
    const em = { findAndCount } as unknown as EntityManager;

    const first = (await paginate(em, Thing, {}, makeQuery(1, 10)))
      .meta as PaginationMeta;
    expect(first).toMatchObject({
      totalPages: 1,
      hasPrevPage: false,
      hasNextPage: false,
    });
  });

  it('honors a caller-supplied orderBy over the default', async () => {
    const findAndCount = jest
      .fn<(...args: any[]) => Promise<any>>()
      .mockResolvedValue([[], 0]);
    const em = { findAndCount } as unknown as EntityManager;

    await paginate(em, Thing, { id: 'x' }, makeQuery(1, 20), {
      orderBy: { id: 'ASC' },
    });

    expect(findAndCount).toHaveBeenCalledWith(
      Thing,
      { id: 'x' },
      expect.objectContaining({ orderBy: { id: 'ASC' } }),
    );
  });
});

describe('paginateByCursor (keyset)', () => {
  function cursorQuery(limit: number, after?: string): CursorQueryDto {
    const q = new CursorQueryDto();
    q.limit = limit;
    q.after = after;
    return q;
  }

  function fakeCursor(over: Partial<Record<string, unknown>> = {}) {
    return {
      items: [{ id: 'a' }],
      totalCount: 42,
      startCursor: 'START',
      endCursor: 'END',
      hasNextPage: true,
      hasPrevPage: false,
      ...over,
    };
  }

  it('maps cursor items + meta and forwards first/after/orderBy', async () => {
    const findByCursor = jest
      .fn<(...args: any[]) => Promise<any>>()
      .mockResolvedValue(fakeCursor());
    const em = { findByCursor } as unknown as EntityManager;

    const result = await paginateByCursor(
      em,
      Thing,
      {},
      cursorQuery(10, 'PREV'),
      {
        orderBy: { id: 'DESC' },
        includeCount: true,
      },
    );

    expect(result.data).toEqual([{ id: 'a' }]);
    expect(result.meta).toBeInstanceOf(CursorMeta);
    expect(result.meta as CursorMeta).toMatchObject({
      limit: 10,
      total: 42,
      startCursor: 'START',
      endCursor: 'END',
      hasNextPage: true,
      hasPrevPage: false,
    });

    const [entityArg, optsArg] = findByCursor.mock.calls[0];
    expect(entityArg).toBe(Thing);
    expect(optsArg).toMatchObject({
      where: {},
      first: 10,
      after: 'PREV',
      orderBy: { id: 'DESC' },
      includeCount: true,
    });
  });

  it('defaults includeCount to false → total undefined', async () => {
    const findByCursor = jest
      .fn<(...args: any[]) => Promise<any>>()
      .mockResolvedValue(fakeCursor({ totalCount: undefined }));
    const em = { findByCursor } as unknown as EntityManager;

    const result = await paginateByCursor(em, Thing, {}, cursorQuery(5), {
      orderBy: { id: 'DESC' },
    });

    expect((result.meta as CursorMeta).total).toBeUndefined();
    expect(findByCursor.mock.calls[0][1]).toMatchObject({
      includeCount: false,
    });
  });
});
