import { performance } from 'node:perf_hooks';
import { summarize } from './upcoming-performance-client.mjs';

const safeErrorCodes = new Set([
  'CLIENT_TIMEOUT',
  'INVALID_RESPONSE',
  'ID_MISMATCH',
  'UPSTREAM_ERROR',
]);

function failure(error) {
  const timedOut =
    error?.code === 'CLIENT_TIMEOUT' ||
    ['TimeoutError', 'VedicGrpcTimeoutError', 'AbortError'].includes(
      error?.name,
    );
  const result = {
    status: timedOut ? 'timeout' : 'error',
    errorCode: timedOut
      ? 'CLIENT_TIMEOUT'
      : safeErrorCodes.has(error?.code)
        ? error.code
        : 'UPSTREAM_ERROR',
  };
  if (
    Number.isInteger(error?.status) &&
    error.status >= 100 &&
    error.status <= 599
  ) {
    result.httpStatus = error.status;
  }
  return result;
}

function summarizeStage(rows) {
  const attempted = rows.filter((row) => row.status !== 'skipped');
  const successful = rows.filter((row) => row.status === 'success');
  return {
    totalCount: attempted.length,
    successCount: successful.length,
    timeoutCount: rows.filter((row) => row.status === 'timeout').length,
    errorCount: rows.filter((row) => row.status === 'error').length,
    skippedCount: rows.length - attempted.length,
    durationMs: summarize(attempted.map((row) => row.durationMs)),
    successDurationMs: summarize(successful.map((row) => row.durationMs)),
  };
}

/**
 * Users are prepared before this shared launch. Each chart is used immediately by
 * its own upcoming call. Real clients own deadlines and must settle their promises.
 * Reports retain only timings, counts, safe failure categories, and user indices.
 */
export async function runChartUpcomingScenario({
  users,
  createChart,
  callUpcoming,
}) {
  if (!Array.isArray(users) || users.length === 0) {
    throw new TypeError('users must be a nonempty array');
  }
  if (typeof createChart !== 'function' || typeof callUpcoming !== 'function') {
    throw new TypeError('createChart and callUpcoming must be functions');
  }
  const inFlight = { chains: 0, chart: 0, upcoming: 0 };
  const maximum = { chains: 0, chart: 0, upcoming: 0 };
  const startedAt = performance.now();

  async function measure(stage, callback) {
    const row = {};
    const dispatchedAt = performance.now();
    maximum[stage] = Math.max(maximum[stage], ++inFlight[stage]);
    let value;
    try {
      value = await callback();
      row.status = 'success';
    } catch (error) {
      Object.assign(row, failure(error));
    } finally {
      row.durationMs = performance.now() - dispatchedAt;
      inFlight[stage]--;
    }
    return { row, value };
  }

  const results = await Promise.all(
    users.map(async (user, userIndex) => {
      const dispatchedAt = performance.now();
      maximum.chains = Math.max(maximum.chains, ++inFlight.chains);
      const chart = await measure('chart', () => createChart(user));
      let upcoming = { row: { status: 'skipped', durationMs: 0 } };
      if (chart.row.status === 'success') {
        upcoming = await measure('upcoming', async () => {
          const response = await callUpcoming(user, chart.value);
          if (
            !response ||
            !['cards', 'pages'].every(
              (field) =>
                Number.isSafeInteger(response[field]) && response[field] >= 0,
            )
          ) {
            throw { code: 'INVALID_RESPONSE' };
          }
          return { cards: response.cards, pages: response.pages };
        });
        if (upcoming.row.status === 'success')
          Object.assign(upcoming.row, upcoming.value);
      }
      inFlight.chains--;
      return {
        userIndex,
        status:
          chart.row.status === 'success'
            ? upcoming.row.status
            : chart.row.status,
        totalDurationMs: performance.now() - dispatchedAt,
        dispatchDelayMs: dispatchedAt - startedAt,
        chart: chart.row,
        upcoming: upcoming.row,
      };
    }),
  );
  const elapsedMs = performance.now() - startedAt;
  const successful = results.filter((row) => row.status === 'success');
  return {
    concurrency: users.length,
    totalUsers: users.length,
    successCount: successful.length,
    timeoutCount: results.filter((row) => row.status === 'timeout').length,
    errorCount: results.filter((row) => row.status === 'error').length,
    skippedUpcomingCount: results.filter(
      (row) => row.upcoming.status === 'skipped',
    ).length,
    maxInFlightChains: maximum.chains,
    maxInFlightChart: maximum.chart,
    maxInFlightUpcoming: maximum.upcoming,
    elapsedMs,
    dispatchDelayMs: summarize(results.map((row) => row.dispatchDelayMs)),
    chart: summarizeStage(results.map((row) => row.chart)),
    upcoming: summarizeStage(results.map((row) => row.upcoming)),
    total: {
      durationMs: summarize(results.map((row) => row.totalDurationMs)),
      successDurationMs: summarize(
        successful.map((row) => row.totalDurationMs),
      ),
    },
    results,
  };
}
