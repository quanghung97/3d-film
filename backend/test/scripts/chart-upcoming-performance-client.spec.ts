// @ts-nocheck
import { jest } from '@jest/globals';
import { runChartUpcomingScenario } from '../../scripts/chart-upcoming-performance-client.mjs';
import { summarize } from '../../scripts/upcoming-performance-client.mjs';

const deferred = () => {
  let resolve;
  const promise = new Promise((done) => {
    resolve = done;
  });
  return { promise, resolve };
};

describe('chart and upcoming performance client', () => {
  it('launches together and immediately uses each exact chart without a global stage barrier', async () => {
    const users = Array.from({ length: 3 }, (_, index) => ({ index }));
    const charts = users.map(({ index }) => ({
      customerId: `private-customer-${index}`,
      chartId: `private-chart-${index}`,
    }));
    const chartGates = users.map(deferred);
    const upcomingGate = deferred();
    const createChart = jest.fn((user) => chartGates[user.index].promise);
    const callUpcoming = jest.fn(async (user, chart) => {
      expect(chart).toBe(charts[user.index]);
      await upcomingGate.promise;
      return { cards: 0, pages: 1, privateResponse: 'excluded' };
    });
    const scenario = runChartUpcomingScenario({
      users,
      createChart,
      callUpcoming,
    });

    await Promise.resolve();
    expect(createChart.mock.calls.map(([user]) => user)).toEqual(users);
    expect(callUpcoming).not.toHaveBeenCalled();
    chartGates[1].resolve(charts[1]);
    await Promise.resolve();
    await Promise.resolve();
    expect(callUpcoming).toHaveBeenCalledTimes(1);
    expect(callUpcoming).toHaveBeenCalledWith(users[1], charts[1]);
    chartGates[0].resolve(charts[0]);
    chartGates[2].resolve(charts[2]);
    await Promise.resolve();
    await Promise.resolve();
    expect(callUpcoming).toHaveBeenCalledTimes(3);
    upcomingGate.resolve();

    const report = await scenario;
    expect(report).toMatchObject({
      concurrency: 3,
      totalUsers: 3,
      successCount: 3,
      timeoutCount: 0,
      errorCount: 0,
      skippedUpcomingCount: 0,
      maxInFlightChains: 3,
      maxInFlightChart: 3,
      maxInFlightUpcoming: 3,
      chart: { totalCount: 3, successCount: 3, skippedCount: 0 },
      upcoming: { totalCount: 3, successCount: 3, skippedCount: 0 },
    });
    expect(report.results.map((row) => row.userIndex)).toEqual([0, 1, 2]);
    expect(report.results.every((row) => row.upcoming.cards === 0)).toBe(true);
    expect(report.dispatchDelayMs).toEqual(
      summarize(report.results.map((row) => row.dispatchDelayMs)),
    );
    expect(report.elapsedMs).toBeGreaterThanOrEqual(
      report.total.durationMs.max,
    );
    expect(JSON.stringify(report)).not.toContain('private-');
    expect(JSON.stringify(report)).not.toContain('privateResponse');
  });

  it('skips upcoming after failed chart creation and reports stage and chain outcomes without retrying', async () => {
    const users = Array.from({ length: 5 }, (_, index) => ({ index }));
    const createChart = jest.fn(async (user) => {
      if (user.index === 0) throw { code: 'CLIENT_TIMEOUT' };
      if (user.index === 1) throw { code: 'ID_MISMATCH', status: 409 };
      return {
        customerId: 'private-customer',
        chartId: `private-${user.index}`,
      };
    });
    const callUpcoming = jest.fn(async (user) => {
      if (user.index === 2) throw { name: 'VedicGrpcTimeoutError' };
      if (user.index === 3) throw { code: 'INVALID_RESPONSE' };
      return { cards: 2, pages: 1 };
    });

    const report = await runChartUpcomingScenario({
      users,
      createChart,
      callUpcoming,
    });

    expect(createChart).toHaveBeenCalledTimes(5);
    expect(callUpcoming.mock.calls.map(([user]) => user.index)).toEqual([
      2, 3, 4,
    ]);
    expect(report).toMatchObject({
      successCount: 1,
      timeoutCount: 2,
      errorCount: 2,
      skippedUpcomingCount: 2,
      chart: {
        totalCount: 5,
        successCount: 3,
        timeoutCount: 1,
        errorCount: 1,
        skippedCount: 0,
        durationMs: { count: 5 },
        successDurationMs: { count: 3 },
      },
      upcoming: {
        totalCount: 3,
        successCount: 1,
        timeoutCount: 1,
        errorCount: 1,
        skippedCount: 2,
        durationMs: { count: 3 },
        successDurationMs: { count: 1 },
      },
      total: { durationMs: { count: 5 }, successDurationMs: { count: 1 } },
    });
    expect(report.results.map((row) => row.status)).toEqual([
      'timeout',
      'error',
      'timeout',
      'error',
      'success',
    ]);
    expect(report.results[0].upcoming).toEqual({
      status: 'skipped',
      durationMs: 0,
    });
    expect(report.results[1].chart).toMatchObject({
      errorCode: 'ID_MISMATCH',
      httpStatus: 409,
    });
    for (const stage of ['chart', 'upcoming']) {
      expect(report[stage].successDurationMs).toEqual(
        summarize(
          report.results
            .filter((row) => row[stage].status === 'success')
            .map((row) => row[stage].durationMs),
        ),
      );
    }
    expect(report.total.successDurationMs).toEqual(
      summarize(
        report.results
          .filter((row) => row.status === 'success')
          .map((row) => row.totalDurationMs),
      ),
    );
  });

  it.each(['TimeoutError', 'VedicGrpcTimeoutError', 'AbortError'])(
    'recognizes a callback %s without using a runner deadline',
    async (name) => {
      const timer = jest.spyOn(globalThis, 'setTimeout');
      try {
        const report = await runChartUpcomingScenario({
          users: [{}],
          createChart: async () => {
            throw { name, message: 'private raw error' };
          },
          callUpcoming: jest.fn(),
        });
        expect(report.timeoutCount).toBe(1);
        expect(report.results[0].chart.errorCode).toBe('CLIENT_TIMEOUT');
        expect(timer).not.toHaveBeenCalled();
      } finally {
        timer.mockRestore();
      }
    },
  );

  it('only emits safe codes, valid HTTP statuses and count fields even with sensitive callback values', async () => {
    const users = [{ index: 0, birthData: 'private-birth-data' }, { index: 1 }];
    const report = await runChartUpcomingScenario({
      users,
      createChart: async () => ({
        customerId: 'private-customer',
        chartId: 'private-chart',
      }),
      callUpcoming: async ({ index }) => {
        if (index === 0)
          throw {
            code: 'private-error-code',
            name: 'private-error-name',
            message: 'private-error-message',
            status: 'private-http-status',
            cause: { code: 'CLIENT_TIMEOUT' },
          };
        return { cards: 1, pages: 1, user: users[0], debug: 'private-debug' };
      },
    });

    expect(report.results[0].upcoming).toMatchObject({
      status: 'error',
      errorCode: 'UPSTREAM_ERROR',
    });
    expect(report.results[0].upcoming).not.toHaveProperty('httpStatus');
    expect(report.results[1].upcoming).toMatchObject({
      status: 'success',
      cards: 1,
      pages: 1,
    });
    expect(JSON.stringify(report)).not.toContain('private-');
  });

  it.each([99, 600, 200.5, '503', NaN])(
    'omits invalid HTTP status %s',
    async (status) => {
      const report = await runChartUpcomingScenario({
        users: [{}],
        createChart: async () => {
          throw { code: 'UPSTREAM_ERROR', status };
        },
        callUpcoming: jest.fn(),
      });
      expect(report.results[0].chart).not.toHaveProperty('httpStatus');
    },
  );

  it.each([
    null,
    { cards: 'private-cards', pages: 1 },
    { cards: -1, pages: 1 },
    { cards: 1, pages: { private: 'value' } },
    { cards: 1, pages: 1.5 },
  ])(
    'rejects malformed upcoming counts without serializing them: %o',
    async (response) => {
      const report = await runChartUpcomingScenario({
        users: [{}],
        createChart: async () => ({
          customerId: 'private-customer',
          chartId: 'private-chart',
        }),
        callUpcoming: async () => response,
      });
      expect(report.results[0].upcoming).toMatchObject({
        status: 'error',
        errorCode: 'INVALID_RESPONSE',
      });
      expect(report.results[0].upcoming).not.toHaveProperty('cards');
      expect(report.results[0].upcoming).not.toHaveProperty('pages');
      expect(JSON.stringify(report)).not.toContain('private');
    },
  );

  it.each([
    { users: [] },
    { users: null },
    { users: {} },
    { users: [{}], createChart: null },
    { users: [{}], callUpcoming: null },
  ])('rejects invalid inputs before dispatch: %o', async (settings) => {
    const createChart = jest.fn();
    const callUpcoming = jest.fn();
    await expect(
      runChartUpcomingScenario({ createChart, callUpcoming, ...settings }),
    ).rejects.toThrow();
    expect(createChart).not.toHaveBeenCalled();
    expect(callUpcoming).not.toHaveBeenCalled();
  });
});
