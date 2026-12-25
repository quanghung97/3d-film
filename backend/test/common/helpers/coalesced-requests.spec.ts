// @ts-nocheck
import { jest } from '@jest/globals';
import { CoalescedRequests } from '@common/helpers';

describe('CoalescedRequests', () => {
  it('cancels one subscriber while preserving work required by another', async () => {
    const cache = new CoalescedRequests();
    const controller = new AbortController();
    let sharedSignal: AbortSignal;
    let finish;
    const start = jest.fn((signal) => {
      sharedSignal = signal;
      return new Promise((resolve) => {
        finish = resolve;
      });
    });
    const first = cache.run('same', start, controller.signal);
    const other = cache.run('same', start);
    await Promise.resolve();
    controller.abort(new Error('cancelled'));
    await expect(first).rejects.toThrow('cancelled');
    expect(start).toHaveBeenCalledTimes(1);
    expect(sharedSignal.aborted).toBe(false);
    finish('result');
    await expect(other).resolves.toBe('result');
  });

  it('aborts the underlying request when its last subscriber cancels and permits a new request', async () => {
    const cache = new CoalescedRequests();
    const controller = new AbortController();
    let sharedSignal: AbortSignal;
    const first = cache.run(
      'same',
      (signal) => {
        sharedSignal = signal;
        return new Promise((_, reject) =>
          signal.addEventListener('abort', () => reject(signal.reason), {
            once: true,
          }),
        );
      },
      controller.signal,
    );
    await Promise.resolve();
    controller.abort(new Error('worker deadline'));
    await expect(first).rejects.toThrow('worker deadline');
    expect(sharedSignal.aborted).toBe(true);
    await expect(cache.run('same', async () => 'replacement')).resolves.toBe(
      'replacement',
    );
  });
});
