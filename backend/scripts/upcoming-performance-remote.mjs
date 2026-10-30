import { AsyncLocalStorage } from 'node:async_hooks';
import { createHash, randomInt, randomUUID } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { performance } from 'node:perf_hooks';
import { fileURLToPath } from 'node:url';
import { parseEnv } from 'node:util';
import { runScenario, summarize } from './upcoming-performance-client.mjs';

const require = createRequire(import.meta.url);
const backend = fileURLToPath(new URL('../', import.meta.url));
const digest = (value) => createHash('sha256').update(value).digest('hex');
const statuses = [
  'OK',
  'CANCELLED',
  'UNKNOWN',
  'INVALID_ARGUMENT',
  'DEADLINE_EXCEEDED',
  'NOT_FOUND',
  'ALREADY_EXISTS',
  'PERMISSION_DENIED',
  'RESOURCE_EXHAUSTED',
  'FAILED_PRECONDITION',
  'ABORTED',
  'OUT_OF_RANGE',
  'UNIMPLEMENTED',
  'INTERNAL',
  'UNAVAILABLE',
  'DATA_LOSS',
  'UNAUTHENTICATED',
];
const numericStatus = (error) =>
  Number.isInteger(error?.code) && error.code >= 0 && error.code <= 16
    ? error.code
    : null;

function argumentsFrom(argv) {
  if (argv.includes('--help')) return { help: true };
  const options = { levels: [10, 100] };
  for (let index = 0; index < argv.length; index += 2) {
    const key = argv[index];
    if (
      !['--fixtures', '--output', '--concurrency', '--env-file'].includes(
        key,
      ) ||
      !argv[index + 1]
    )
      throw new Error(
        'Use --fixtures <private-json> --output <directory> [--concurrency 10|100|10,100] [--env-file <private-env>]',
      );
    if (key === '--concurrency') {
      if (!['10', '100', '10,100'].includes(argv[index + 1]))
        throw new Error('Concurrency must be 10, 100 or 10,100');
      options.levels = argv[index + 1].split(',').map(Number);
    } else if (key === '--env-file')
      options.envFile = path.resolve(argv[index + 1]);
    else options[key.slice(2)] = path.resolve(argv[index + 1]);
  }
  if (!options.fixtures || !options.output)
    throw new Error('Both --fixtures and --output are required');
  return options;
}

function configuration(envFile = path.join(backend, '.env')) {
  const env = parseEnv(readFileSync(envFile, 'utf8'));
  const host = env.GRPC_TARGET_HOST?.trim();
  const port = Number(env.GRPC_TARGET_PORT ?? 443);
  const tls = (env.GRPC_USE_TLS ?? 'true').toLowerCase();
  const timeoutMs = Number(env.VEDIC_GRPC_UNARY_TIMEOUT_MS ?? 30000);
  if (!host || /\s/.test(host) || !env.PARTNER_API_KEY?.trim())
    throw new Error('GRPC_TARGET_HOST and PARTNER_API_KEY must be configured');
  if (!Number.isInteger(port) || port < 1 || port > 65535)
    throw new Error('GRPC_TARGET_PORT must be a valid port');
  if (!['true', 'false'].includes(tls))
    throw new Error('GRPC_USE_TLS must be true or false');
  if (!Number.isSafeInteger(timeoutMs) || timeoutMs <= 0)
    throw new Error('VEDIC_GRPC_UNARY_TIMEOUT_MS must be positive');
  const url = /^https?:\/\//i.test(host) ? new URL(host) : null;
  if (
    url?.username ||
    url?.password ||
    url?.search ||
    url?.hash ||
    (!url && /[@/?#]/.test(host))
  )
    throw new Error('gRPC target must not contain credentials or query data');
  return {
    key: env.PARTNER_API_KEY,
    options: { host, port, useTls: tls === 'true' },
    timeoutMs,
    target: {
      host: url?.hostname ?? host,
      port,
      configuredUseTls: tls === 'true',
      effectiveUseTls: url
        ? url.protocol === 'https:'
        : tls === 'true' || port === 443,
    },
  };
}

function fixturesFrom(filename) {
  const rows = JSON.parse(readFileSync(filename, 'utf8'));
  if (!Array.isArray(rows) || !rows.length)
    throw new Error(
      'Fixtures must be a nonempty array of existing chart settings',
    );
  const unique = new Map();
  const salt = randomUUID();
  for (const row of rows) {
    if (
      !['customerId', 'chartId', 'currentTimezone'].every(
        (key) => typeof row[key] === 'string' && row[key].trim(),
      ) ||
      !['vedic', 'western'].includes(row.mode) ||
      !['en', 'vi'].includes(row.language)
    )
      throw new Error(
        'Each fixture needs customerId, chartId, mode, currentTimezone and language',
      );
    try {
      new Intl.DateTimeFormat('en', { timeZone: row.currentTimezone });
    } catch {
      throw new Error('Fixture timezone must be valid');
    }
    const identity = JSON.stringify([row.customerId, row.chartId]);
    if (!unique.has(identity))
      unique.set(identity, {
        customerId: row.customerId,
        chartId: row.chartId,
        mode: row.mode,
        currentTimezone: row.currentTimezone,
        language: row.language,
        subjectRef: digest(salt + identity).slice(0, 20),
      });
  }
  const pool = [...unique.values()];
  for (let index = pool.length - 1; index > 0; index--) {
    const other = randomInt(index + 1);
    [pool[index], pool[other]] = [pool[other], pool[index]];
  }
  return { pool, inputCount: rows.length };
}

function population(users) {
  const count = (key) =>
    Object.fromEntries(
      [...new Set(users.map((user) => user[key]))].map((value) => [
        value,
        users.filter((user) => user[key] === value).length,
      ]),
    );
  const distinctCharts = new Set(users.map((user) => user.subjectRef)).size;
  return {
    requests: users.length,
    distinctCustomers: new Set(users.map((user) => user.customerId)).size,
    distinctCharts,
    repeatedChartRequests: users.length - distinctCharts,
    mode: count('mode'),
    language: count('language'),
  };
}

async function main() {
  const options = argumentsFrom(process.argv.slice(2));
  if (options.help) {
    console.log(
      'Usage: node scripts/upcoming-performance-remote.mjs --fixtures <private-json> --output <directory> [--concurrency 10|100|10,100] [--env-file <private-env>]\nReads backend/.env by default, or the explicit --env-file. Calls only UpcomingTransits: one smoke, then one burst per selected level (default 10,100). No retries, continuation calls, chart creation or DB writes from this script. Stops before load after smoke failure, and skips remaining levels after any burst failure.',
    );
    return;
  }
  if (
    ['results.json', 'report.md'].some((name) =>
      existsSync(path.join(options.output, name)),
    )
  )
    throw new Error(
      'Output results.json or report.md already exists; choose a fresh output directory',
    );
  const config = configuration(options.envFile);
  const { pool, inputCount } = fixturesFrom(options.fixtures);
  const sdkPackage = require('public-vedic-sdk/package.json');
  if (sdkPackage.version !== '0.2.5')
    throw new Error('This harness requires public-vedic-sdk 0.2.5');
  const { JyotishClient } = require('public-vedic-sdk');
  const sources = {
    remote: fileURLToPath(import.meta.url),
    client: fileURLToPath(
      new URL('./upcoming-performance-client.mjs', import.meta.url),
    ),
    sdk: require.resolve('public-vedic-sdk/dist/client.js'),
  };
  const maximumMeasuredRequests = options.levels.reduce(
    (sum, level) => sum + level,
    0,
  );
  const planned = Array.from(
    { length: maximumMeasuredRequests + 1 },
    (_, index) => pool[index % pool.length],
  );
  const report = {
    startedAt: new Date().toISOString(),
    status: 'preparing',
    scope:
      'Direct remote SDK gRPC UpcomingTransits; excludes deployed Home HTTP, mobile and onboarding',
    target: config.target,
    request: {
      horizonDays: 30,
      lookbackDays: 'omitted; server default expected 14',
      cursor: 'omitted; first page only',
      timeoutMs: config.timeoutMs,
    },
    workload: {
      levels: options.levels,
      burstsPerLevel: 1,
      maximumMeasuredRequests,
      smokeExcluded: true,
      fixtureRows: inputCount,
      uniqueAvailableCharts: pool.length,
      plan: population(planned),
      reuseAcrossSmokeAndBursts: pool.length < planned.length,
    },
    sdkVersion: sdkPackage.version,
    sourceSha256: Object.fromEntries(
      Object.entries(sources).map(([name, filename]) => [
        name,
        digest(readFileSync(filename)),
      ]),
    ),
    limitations: [
      'Server CPU, replica count, deployment revision, result caching and DB read-only enforcement cannot be verified remotely.',
      'Only the UpcomingTransits read endpoint is invoked; server-side authentication/access logging side effects are unknown.',
      'No deployment, createChart, REST discovery, retries, continuation cursors or cache-busting fields are performed by this script.',
      'Existing charts may be reused when the supplied pool is smaller than the selected request count plus smoke; per-burst and overall distinct counts are reported.',
      'Client cancellation/deadline does not establish server computation cancellation; remaining levels in this run are skipped after any failed burst.',
      'Connection readiness and smoke are excluded from measured burst timing. Throughput is burst completion rate, not sustained capacity.',
    ],
    scenarios: [],
  };
  const telemetry = { grpcCalls: 0, grpcCallbacks: 0 };
  const measuredUsers = [];
  const contexts = new AsyncLocalStorage();
  mkdirSync(options.output, { recursive: true, mode: 0o700 });
  const sdk = new JyotishClient(config.key, config.options);
  const nativeUpcoming = sdk.stub.UpcomingTransits.bind(sdk.stub);
  sdk.stub.UpcomingTransits = (request, metadata, options, callback) => {
    const context = contexts.getStore();
    telemetry.grpcCalls++;
    context.grpcCalls++;
    return nativeUpcoming(request, metadata, options, (error, response) => {
      telemetry.grpcCallbacks++;
      context.grpcStatus = error ? numericStatus(error) : 0;
      if (context.resultRow) context.resultRow.grpcStatus = context.grpcStatus;
      try {
        callback(error, response);
      } catch {
        context.clientMappingFailure = true;
        if (context.resultRow) context.resultRow.clientMappingFailure = true;
        const mappingError = new Error('SDK response mapping failed');
        mappingError.code = 'SDK_RESPONSE_ERROR';
        callback(mappingError);
      }
    });
  };
  const run = async (users) => {
    const states = users.map(() => ({ grpcCalls: 0, grpcStatus: null }));
    const result = await runScenario({
      concurrency: users.length,
      requestTimeoutMs: config.timeoutMs,
      createUser: (index) => ({ ...users[index], index }),
      callUpcoming: (user, { signal }) =>
        contexts.run(states[user.index], async () => {
          const context = states[user.index];
          try {
            const { customerId, chartId, mode, currentTimezone, language } =
              user;
            const response = await sdk.upcomingTransits(
              {
                customerId,
                chartId,
                mode,
                currentTimezone,
                language,
                horizonDays: 30,
              },
              { signal, deadline: Date.now() + config.timeoutMs },
            );
            context.hasContinuation = !!response.nextCursor;
            return { cards: response.cards.length, pages: context.grpcCalls };
          } catch {
            const code = context.grpcStatus;
            const responseFailure = context.clientMappingFailure || code === 0;
            const error = new Error(
              responseFailure || code === null
                ? 'SDK response or transport failure'
                : `gRPC ${statuses[code]}`,
            );
            error.code = responseFailure
              ? 'SDK_RESPONSE_ERROR'
              : (code ?? 'SDK_RESPONSE_ERROR');
            throw error;
          }
        }),
    });
    for (const row of result.results) {
      const state = states[row.userIndex];
      if (state.grpcStatus === 4) row.status = 'timeout';
      Object.assign(row, {
        subjectRef: users[row.userIndex].subjectRef,
        mode: users[row.userIndex].mode,
        language: users[row.userIndex].language,
        grpcStatus: state.grpcStatus,
        clientMappingFailure: state.clientMappingFailure ?? false,
        grpcCalls: state.grpcCalls,
        pages: state.grpcCalls,
        hasContinuation: state.hasContinuation ?? null,
      });
      state.resultRow = row;
    }
    for (const [key, status] of [
      ['successCount', 'success'],
      ['timeoutCount', 'timeout'],
      ['errorCount', 'error'],
    ])
      result[key] = result.results.filter(
        (row) => row.status === status,
      ).length;
    result.successDurationMs = summarize(
      result.results
        .filter((row) => row.status === 'success')
        .map((row) => row.durationMs),
    );
    result.grpcCalls = states.reduce((sum, state) => sum + state.grpcCalls, 0);
    result.population = population(users);
    return result;
  };
  try {
    const readyStarted = performance.now();
    await new Promise((resolve, reject) =>
      sdk.stub.waitForReady(Date.now() + config.timeoutMs, (error) =>
        error ? reject(error) : resolve(),
      ),
    );
    report.connectionReadyMs = performance.now() - readyStarted;
    report.smoke = await run(planned.slice(0, 1));
    if (report.smoke.successCount !== 1) {
      report.status = 'smoke-failed';
      report.skipped = options.levels.map((concurrency) => ({
        concurrency,
        reason: 'smoke-failed',
      }));
    } else {
      let offset = 1;
      report.status = 'complete';
      for (const [index, concurrency] of options.levels.entries()) {
        const users = planned.slice(offset, offset + concurrency);
        offset += concurrency;
        measuredUsers.push(...users);
        const scenario = await run(users);
        report.scenarios.push(scenario);
        if (scenario.successCount !== concurrency) {
          const remaining = options.levels.slice(index + 1);
          report.status = remaining.length
            ? `stopped-after-${concurrency}-user-failure`
            : 'complete-with-errors';
          report.skipped = remaining.map((level) => ({
            concurrency: level,
            reason: `${concurrency}-user-timeout-or-error; remote drain unknown`,
          }));
          break;
        }
      }
    }
  } catch (error) {
    report.status = 'failed';
    report.failure = {
      grpcStatus: numericStatus(error),
      message:
        'Connection readiness or benchmark operation failed; raw remote error omitted',
    };
    report.skipped = options.levels
      .filter(
        (concurrency) =>
          !report.scenarios.some(
            (scenario) => scenario.concurrency === concurrency,
          ),
      )
      .map((concurrency) => ({
        concurrency,
        reason: 'connection-or-benchmark-operation-failed',
      }));
  } finally {
    sdk.stub.close();
    await new Promise((resolve) => setImmediate(resolve));
    report.finishedAt = new Date().toISOString();
    report.workload.actualMeasuredPopulation = population(measuredUsers);
    report.telemetry = {
      ...telemetry,
      clientCallbacksOutstanding: telemetry.grpcCalls - telemetry.grpcCallbacks,
    };
    writeFileSync(
      path.join(options.output, 'results.json'),
      JSON.stringify(report, null, 2) + '\n',
      { flag: 'wx', mode: 0o600 },
    );
    writeFileSync(path.join(options.output, 'report.md'), markdown(report), {
      flag: 'wx',
      mode: 0o600,
    });
  }
  console.log(
    JSON.stringify({
      status: report.status,
      grpcCalls: telemetry.grpcCalls,
      output: options.output,
    }),
  );
  if (report.status !== 'complete') process.exitCode = 1;
}

function markdown(report) {
  const number = (value) =>
    value === null || value === undefined ? 'n/a' : value.toFixed(2);
  const rows = report.scenarios.map(
    (scenario) =>
      `| ${scenario.concurrency} | ${scenario.successCount}/${scenario.totalRequests} | ${scenario.timeoutCount} | ${scenario.errorCount} | ${number(scenario.durationMs.p50)} | ${number(scenario.durationMs.p95)} | ${number(scenario.durationMs.max)} | ${scenario.maxInFlight} | ${scenario.grpcCalls} | ${scenario.population.distinctCharts} |`,
  );
  return `# Remote Upcoming Events performance\n\nRun: ${report.startedAt}. Status: ${report.status}.\n\n${report.scope}. Target: ${report.target.host}:${report.target.port}; TLS: ${report.target.effectiveUseTls}. No server deployment is performed or assumed.\n\nOne existing-chart smoke is excluded. Connection readiness: ${number(report.connectionReadyMs)} ms. Horizon 30 days, omitted lookback (server default expected 14), one first-page call per request, native deadline ${report.request.timeoutMs} ms.\n\n| Concurrent users | Success | Timeouts | Errors | p50 ms | p95 ms | Max ms | Max client in flight | gRPC calls | Distinct charts |\n|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n${rows.join('\n')}\n\nFixture reuse across smoke and bursts: ${report.workload.reuseAcrossSmokeAndBursts}. Available unique charts: ${report.workload.uniqueAvailableCharts}. Skipped: ${JSON.stringify(report.skipped ?? [])}.\n\nRaw sanitized per-request durations, numeric gRPC statuses, card counts, mode/language, hashed subject references and source hashes are in results.json; cards, chart/customer IDs and credentials are omitted. All-request latency includes timeout-censored/error samples; successful latency is reported separately in JSON.\n\n${report.limitations.map((line) => `- ${line}`).join('\n')}\n`;
}

await main().catch(() => {
  console.error(
    'Remote benchmark failed before completion; raw error omitted to protect configuration and chart identifiers. Check arguments/configuration and use a fresh output directory.',
  );
  process.exitCode = 1;
});
