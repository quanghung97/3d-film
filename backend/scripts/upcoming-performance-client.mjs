import { performance } from 'node:perf_hooks';

// Nearest-rank percentiles; retain raw samples in results for other analyses.
export function summarize(values) {
  const sorted = [...values].sort((a, b) => a - b);
  const count = sorted.length;
  const percentile = (p) => (count ? sorted[Math.ceil(count * p) - 1] : null);
  return {
    count,
    min: count ? sorted[0] : null,
    max: count ? sorted[count - 1] : null,
    mean: count ? sorted.reduce((sum, value) => sum + value, 0) / count : null,
    p50: percentile(0.5),
    p90: percentile(0.9),
    p95: percentile(0.95),
    p99: percentile(0.99),
  };
}

/**
 * Run local, closed-loop users against the supplied real Home-style operation.
 * createUser owns fixture uniqueness. Setup completes before the shared start.
 * maxInFlight counts client-observed calls; abort does not prove compute stopped.
 */
export async function runScenario({
  concurrency,
  requestsPerUser = 1,
  requestTimeoutMs = 10_000,
  createUser,
  callUpcoming,
  onProgress,
}) {
  for (const [name, value] of Object.entries({
    concurrency,
    requestsPerUser,
  })) {
    if (!Number.isSafeInteger(value) || value < 1) {
      throw new RangeError(`${name} must be a positive safe integer`);
    }
  }
  if (!Number.isFinite(requestTimeoutMs) || requestTimeoutMs <= 0) {
    throw new RangeError('requestTimeoutMs must be positive and finite');
  }
  const users = await Promise.all(
    Array.from({ length: concurrency }, (_, index) => createUser(index)),
  );
  const totalRequests = concurrency * requestsPerUser;
  const results = [];
  let inFlight = 0;
  let maxInFlight = 0;
  let skippedCount = 0;
  const startedAt = performance.now();

  await Promise.all(
    users.map(async (user, userIndex) => {
      let scheduledAt = startedAt;
      for (
        let requestIndex = 0;
        requestIndex < requestsPerUser;
        requestIndex++
      ) {
        const controller = new AbortController();
        const dispatchedAt = performance.now();
        const row = {
          userIndex,
          requestIndex,
          scheduledAtMs: scheduledAt - startedAt,
          dispatchedAtMs: dispatchedAt - startedAt,
          dispatchDelayMs: dispatchedAt - scheduledAt,
        };
        maxInFlight = Math.max(maxInFlight, ++inFlight);
        let timedOut = false;
        let timer;
        try {
          const deadline = new Promise((_, reject) => {
            timer = setTimeout(() => {
              timedOut = true;
              const error = new Error(
                `Request timed out after ${requestTimeoutMs}ms`,
              );
              controller.abort(error);
              reject(error);
            }, requestTimeoutMs);
          });
          const response = await Promise.race([
            callUpcoming(user, { signal: controller.signal }),
            deadline,
          ]);
          row.status = 'success';
          row.cards = Array.isArray(response.cards)
            ? response.cards.length
            : response.cards;
          row.pages = response.pages;
        } catch (error) {
          row.status = timedOut ? 'timeout' : 'error';
          row.error = String(error?.message ?? error).slice(0, 300);
          row.errorCode = error?.code ?? error?.cause?.code;
          row.httpStatus = error?.status;
        } finally {
          clearTimeout(timer);
          inFlight--;
          scheduledAt = performance.now();
          row.durationMs = scheduledAt - dispatchedAt;
        }
        if (timedOut) skippedCount += requestsPerUser - requestIndex - 1;
        results.push(row);
        onProgress?.({
          completedRequests: results.length,
          totalRequests,
          skippedCount,
          elapsedMs: performance.now() - startedAt,
          lastResult: row,
        });
        // The engine may still be working after abort; never replace timed-out work.
        if (timedOut) break;
      }
    }),
  );
  const elapsedMs = performance.now() - startedAt;
  const successCount = results.filter((row) => row.status === 'success').length;
  return {
    concurrency,
    requestsPerUser,
    totalRequests,
    successCount,
    timeoutCount: results.filter((row) => row.status === 'timeout').length,
    errorCount: results.filter((row) => row.status === 'error').length,
    skippedCount,
    maxInFlight,
    elapsedMs,
    observedRps: results.length / (elapsedMs / 1000),
    durationMs: summarize(results.map((row) => row.durationMs)),
    successDurationMs: summarize(
      results
        .filter((row) => row.status === 'success')
        .map((row) => row.durationMs),
    ),
    dispatchDelayMs: summarize(results.map((row) => row.dispatchDelayMs)),
    results,
  };
}
