// @ts-nocheck
import { jest } from '@jest/globals';
import {
  runScenario,
  summarize,
} from '../../scripts/upcoming-performance-client.mjs';

const deferred = () => {
  let resolve;
  const promise = new Promise((done) => {
    resolve = done;
  });
  return { promise, resolve };
};

describe('upcoming performance client', () => {
  it('releases distinct pre-generated users together and bounds in-flight calls', async () => {
    const ready = deferred();
    const release = deferred();
    const created = [];
    const calls = [];
    let inFlight = 0;
    let maxInFlight = 0;
    const createUser = jest.fn(async (index) => {
      const user = { id: `user-${index}` };
      created.push(user);
      if (index === 2) await ready.promise;
      return user;
    });
    const callUpcoming = jest.fn(async (user, { signal }) => {
      expect(created).toHaveLength(3);
      expect(signal.aborted).toBe(false);
      calls.push(user);
      maxInFlight = Math.max(maxInFlight, ++inFlight);
      if (calls.length === 3) release.resolve();
      await release.promise;
      inFlight--;
      return { cards: 6, pages: 2, largeResponse: 'excluded' };
    });
    const scenario = runScenario({
      concurrency: 3,
      requestsPerUser: 2,
      createUser,
      callUpcoming,
    });

    await Promise.resolve();
    expect(callUpcoming).not.toHaveBeenCalled();
    ready.resolve();
    const report = await scenario;

    expect(createUser.mock.calls.map(([index]) => index)).toEqual([0, 1, 2]);
    expect(new Set(created).size).toBe(3);
    expect(calls).toHaveLength(6);
    for (const user of created) {
      expect(calls.filter((called) => called === user)).toHaveLength(2);
    }
    expect(maxInFlight).toBe(3);
    expect(report.maxInFlight).toBe(3);
    expect(report).toMatchObject({
      totalRequests: 6,
      successCount: 6,
      timeoutCount: 0,
      errorCount: 0,
      skippedCount: 0,
    });
    expect(report.durationMs.count).toBe(6);
    expect(report.successDurationMs.count).toBe(6);
    expect(report.dispatchDelayMs.count).toBe(6);
    expect(report.observedRps).toBeGreaterThan(0);
    expect(report.results[0]).toMatchObject({
      status: 'success',
      cards: 6,
      pages: 2,
    });
    expect(report.results[0]).not.toHaveProperty('largeResponse');
  });

  it('reports nearest-rank percentiles without changing the input', () => {
    const values = [50, 10, 40, 20, 30];

    expect(summarize(values)).toEqual({
      count: 5,
      min: 10,
      max: 50,
      mean: 30,
      p50: 30,
      p90: 50,
      p95: 50,
      p99: 50,
    });
    expect(values).toEqual([50, 10, 40, 20, 30]);
    expect(summarize([])).toEqual({
      count: 0,
      min: null,
      max: null,
      mean: null,
      p50: null,
      p90: null,
      p95: null,
      p99: null,
    });
  });

  it('counts errors and aborts timeouts without retrying or replacing timed-out work', async () => {
    const progress = jest.fn();
    const signals = [];
    const callUpcoming = jest.fn(async (user, { signal }) => {
      signals.push(signal);
      if (user.index === 0) {
        const error = new Error('engine rejected request');
        error.code = 'ENGINE_UNAVAILABLE';
        error.status = 503;
        throw error;
      }
      if (user.index === 1) {
        // Deliberately ignore abort: the client deadline cannot prove compute stopped.
        return new Promise(() => {});
      }
      return { cards: 3, pages: 1 };
    });

    const report = await runScenario({
      concurrency: 3,
      requestsPerUser: 2,
      requestTimeoutMs: 15,
      createUser: (index) => ({ index }),
      callUpcoming,
      onProgress: progress,
    });

    expect(report).toMatchObject({
      totalRequests: 6,
      successCount: 2,
      timeoutCount: 1,
      errorCount: 2,
      skippedCount: 1,
    });
    expect(callUpcoming).toHaveBeenCalledTimes(5);
    expect(
      report.results.filter((row) => row.status === 'timeout'),
    ).toHaveLength(1);
    expect(report.results.find((row) => row.status === 'error').error).toBe(
      'engine rejected request',
    );
    expect(report.results.find((row) => row.status === 'error')).toMatchObject({
      errorCode: 'ENGINE_UNAVAILABLE',
      httpStatus: 503,
    });
    expect(signals.filter((signal) => signal.aborted)).toHaveLength(1);
    expect(report.durationMs.count).toBe(5);
    expect(report.successDurationMs.count).toBe(2);
    expect(progress).toHaveBeenCalledTimes(5);
    expect(progress.mock.calls.at(-1)[0]).toMatchObject({
      completedRequests: 5,
      totalRequests: 6,
      skippedCount: 1,
    });
  });

  it.each([
    { concurrency: 0 },
    { concurrency: 1.5 },
    { concurrency: 1, requestsPerUser: 0 },
    { concurrency: 1, requestTimeoutMs: 0 },
  ])(
    'rejects invalid workload settings before creating users: %o',
    async (settings) => {
      const createUser = jest.fn();
      await expect(
        runScenario({ ...settings, createUser, callUpcoming: jest.fn() }),
      ).rejects.toThrow();
      expect(createUser).not.toHaveBeenCalled();
    },
  );
});
