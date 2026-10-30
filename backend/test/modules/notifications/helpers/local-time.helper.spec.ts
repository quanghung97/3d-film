// @ts-nocheck
import { jest } from '@jest/globals';
import { localHHmmWindow } from '@/modules/notifications/helpers/local-time.helper';

describe('notification timezone window reuse', () => {
  afterEach(() => jest.restoreAllMocks());

  it('covers the local date boundary when no tick cache is supplied', () => {
    expect(localHHmmWindow(new Date('2026-10-14T00:01:00Z'), 'UTC', 3)).toEqual(
      new Set(['00:01', '00:00', '23:59']),
    );
  });

  it('formats one timezone window once for all users in the same tick', () => {
    const format = jest.spyOn(Intl, 'DateTimeFormat');
    const now = new Date('2026-10-14T00:01:00Z');
    const cache = new Map();
    const first = localHHmmWindow(now, 'Asia/Ho_Chi_Minh', 3, cache);
    expect(first).toEqual(new Set(['07:01', '07:00', '06:59']));
    expect(format).toHaveBeenCalledTimes(3);
    expect(localHHmmWindow(now, 'Asia/Ho_Chi_Minh', 3, cache)).toBe(first);
    expect(format).toHaveBeenCalledTimes(3);
    expect(localHHmmWindow(now, 'UTC', 3, cache)).toEqual(
      new Set(['00:01', '00:00', '23:59']),
    );
    expect(format).toHaveBeenCalledTimes(6);
  });

  it('rebuilds the window for the next tick using a fresh cache', () => {
    const now = new Date('2026-10-14T00:01:00Z');
    const first = localHHmmWindow(now, 'UTC', 3, new Map());
    const next = localHHmmWindow(
      new Date(now.getTime() + 60_000),
      'UTC',
      3,
      new Map(),
    );
    expect(next).not.toBe(first);
    expect(next).toEqual(new Set(['00:02', '00:01', '00:00']));
  });
});
