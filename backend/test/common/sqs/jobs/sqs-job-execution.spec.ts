// @ts-nocheck
import { jest } from '@jest/globals';
import {
  resolveBackoffSeconds,
  runWithTimeout,
  buildLockKey,
  advisoryLockKeys,
  JobTimeoutError,
  SQS_VISIBILITY_MAX,
} from '@common/sqs/helpers';

describe('resolveBackoffSeconds', () => {
  it('returns the flat delay for a number backoff regardless of attempt', () => {
    expect(resolveBackoffSeconds(30, 1)).toBe(30);
    expect(resolveBackoffSeconds(30, 5)).toBe(30);
  });

  it('returns per-attempt delays for an array backoff (1-based)', () => {
    expect(resolveBackoffSeconds([10, 30, 60], 1)).toBe(10);
    expect(resolveBackoffSeconds([10, 30, 60], 2)).toBe(30);
    expect(resolveBackoffSeconds([10, 30, 60], 3)).toBe(60);
  });

  it('reuses the last array entry for attempts past its length', () => {
    expect(resolveBackoffSeconds([10, 30, 60], 9)).toBe(60);
  });

  it('clamps to the [0, max] ChangeMessageVisibility range', () => {
    expect(resolveBackoffSeconds(-5, 1)).toBe(0);
    expect(resolveBackoffSeconds(SQS_VISIBILITY_MAX + 1000, 1)).toBe(
      SQS_VISIBILITY_MAX,
    );
  });
});

describe('runWithTimeout', () => {
  it('signals cancellation before surfacing a timeout', async () => {
    const controller = new AbortController();
    const work = new Promise(() => {});
    const onTimeout = jest.fn(() => controller.abort());
    await expect(runWithTimeout(work, 0.001, onTimeout)).rejects.toBeInstanceOf(
      JobTimeoutError,
    );
    expect(controller.signal.aborted).toBe(true);
    expect(onTimeout).toHaveBeenCalledTimes(1);
  });

  it('never cancels completed work', async () => {
    const onTimeout = jest.fn();
    await expect(
      runWithTimeout(Promise.resolve('ok'), 1, onTimeout),
    ).resolves.toBe('ok');
    expect(onTimeout).not.toHaveBeenCalled();
  });
  it('returns the work result when no timeout is set', async () => {
    await expect(runWithTimeout(Promise.resolve('ok'), 0)).resolves.toBe('ok');
  });

  it('resolves work that finishes before the timeout', async () => {
    const work = new Promise<string>((res) => setTimeout(() => res('done'), 5));
    await expect(runWithTimeout(work, 1)).resolves.toBe('done');
  });

  it('rejects with JobTimeoutError when work exceeds the timeout', async () => {
    const slow = new Promise<string>((res) =>
      setTimeout(() => res('late'), 100),
    );
    // 0.01s timeout (10ms) — fires before the 100ms work.
    await expect(runWithTimeout(slow, 0.01)).rejects.toBeInstanceOf(
      JobTimeoutError,
    );
  });
});

describe('buildLockKey', () => {
  it('builds a key from uniqueBy fields in order', () => {
    const key = buildLockKey('notification', { notificationId: 'abc', x: 1 }, [
      'notificationId',
    ]);
    expect(key).toBe('notification:notificationId="abc"');
  });

  it('falls back to the whole payload when no uniqueBy given', () => {
    const key = buildLockKey('email', { to: 'a@b.com' });
    expect(key).toBe('email:{"to":"a@b.com"}');
  });
});

describe('advisoryLockKeys', () => {
  it('produces two signed 32-bit ints', () => {
    const [a, b] = advisoryLockKeys('notification:notificationId="abc"');
    expect(Number.isInteger(a)).toBe(true);
    expect(Number.isInteger(b)).toBe(true);
    expect(a).toBeGreaterThanOrEqual(-(2 ** 31));
    expect(a).toBeLessThanOrEqual(2 ** 31 - 1);
    expect(a).not.toBe(b);
  });

  it('is deterministic for the same key', () => {
    expect(advisoryLockKeys('k')).toEqual(advisoryLockKeys('k'));
  });
});
