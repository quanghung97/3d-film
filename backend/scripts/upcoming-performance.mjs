import { fork, execFileSync } from 'node:child_process';
import { mkdirSync, writeFileSync, createWriteStream } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import os from 'node:os';
import { runScenario, summarize } from './upcoming-performance-client.mjs';
import {
  prepareHttpUsers,
  callUpcoming,
  closeHttpUsers,
} from './upcoming-performance-http.mjs';

const filename = fileURLToPath(import.meta.url);
const backendPath = path.resolve(path.dirname(filename), '..');

// Both servers have independent event loops; the load generator runs separately.
if (process.argv[2] === '--worker') {
  let harness;
  process.on('message', async ({ id, command, options }) => {
    try {
      if (command === 'start') {
        const module = await import(
          options.kind === 'core'
            ? './upcoming-performance-core.mjs'
            : './upcoming-performance-api.mjs'
        );
        harness =
          options.kind === 'core'
            ? await module.startCoreHarness({
                ...options,
                onProgress: (progress) => process.send({ progress }),
              })
            : await module.startApiHarness(options);
        process.send({
          id,
          result: {
            target: harness.target,
            url: harness.url,
            fixtures: harness.fixtures,
            telemetry: harness.telemetry,
          },
        });
      } else if (command === 'snapshot') {
        const cpu = process.cpuUsage();
        process.send({
          id,
          result: {
            ...harness.telemetry,
            cpuUserMs: cpu.user / 1000,
            cpuSystemMs: cpu.system / 1000,
            rssBytes: process.memoryUsage().rss,
            heapUsedBytes: process.memoryUsage().heapUsed,
          },
        });
      } else if (command === 'close') {
        await harness?.close();
        process.send({ id, result: true }, () => process.exit(0));
      }
    } catch (error) {
      process.send({ id, error: String(error?.stack ?? error).slice(0, 3000) });
    }
  });
  process.on('disconnect', () => process.exit(1));
} else {
  await main();
}

function argumentsFrom(argv) {
  const options = {
    concurrency: [10, 100, 1000],
    rounds: 3,
    timeoutMs: 10000,
    seed: 20261016,
  };
  for (let index = 0; index < argv.length; index += 2) {
    const key = argv[index],
      value = argv[index + 1];
    if (key === '--help') return { help: true };
    if (!value) throw new Error(`Missing value for ${key}`);
    if (key === '--core-backend') options.coreBackendPath = path.resolve(value);
    else if (key === '--concurrency')
      options.concurrency = value.split(',').map(Number);
    else if (key === '--rounds') options.rounds = Number(value);
    else if (key === '--timeout-ms') options.timeoutMs = Number(value);
    else if (key === '--seed') options.seed = Number(value);
    else if (key === '--output') options.output = path.resolve(value);
    else throw new Error(`Unknown option ${key}`);
  }
  if (!options.coreBackendPath)
    throw new Error('--core-backend must point to the real local Core backend');
  if (
    !options.concurrency.length ||
    options.concurrency.some((n) => !Number.isInteger(n) || n < 1 || n > 1000)
  )
    throw new Error('Concurrency must be integers from 1 to 1000');
  if (
    !Number.isInteger(options.rounds) ||
    options.rounds < 1 ||
    options.rounds > 10
  )
    throw new Error('Rounds must be from 1 to 10');
  if (
    !Number.isInteger(options.timeoutMs) ||
    options.timeoutMs < 100 ||
    options.timeoutMs > 120000
  )
    throw new Error('Timeout must be from 100 to 120000 ms');
  if (
    !Number.isInteger(options.seed) ||
    options.seed < 0 ||
    options.seed > 0xffffffff
  )
    throw new Error('Seed must be a uint32');
  return options;
}

function worker(kind, output) {
  const child = fork(filename, ['--worker'], {
    cwd: backendPath,
    stdio: ['ignore', 'pipe', 'pipe', 'ipc'],
  });
  const log = createWriteStream(path.join(output, `${kind}.log`));
  child.stdout.pipe(log, { end: false });
  child.stderr.pipe(log, { end: false });
  child.on('exit', () => log.end());
  let sequence = 0;
  const pending = new Map();
  child.on('message', ({ id, result, error, progress }) => {
    if (progress)
      console.log(
        `Preparing real charts ${progress.prepared}/${progress.total}`,
      );
    const request = pending.get(id);
    if (!request) return;
    clearTimeout(request.timer);
    pending.delete(id);
    if (error) request.reject(new Error(error));
    else request.resolve(result);
  });
  child.on('exit', (code, signal) => {
    for (const request of pending.values()) {
      clearTimeout(request.timer);
      request.reject(new Error(`${kind} exited (${code ?? signal})`));
    }
    pending.clear();
  });
  return {
    child,
    request(command, options, timeoutMs = 60000) {
      return new Promise((resolve, reject) => {
        const id = ++sequence;
        const timer = setTimeout(() => {
          pending.delete(id);
          reject(new Error(`${kind} ${command} exceeded ${timeoutMs}ms`));
        }, timeoutMs);
        pending.set(id, { resolve, reject, timer });
        child.send({ id, command, options });
      });
    },
    async close() {
      try {
        if (child.connected) await this.request('close', undefined, 5000);
      } finally {
        if (child.exitCode === null) child.kill('SIGTERM');
      }
    },
  };
}

function delta(before, after) {
  const gauges = new Set([
    'active',
    'maxActive',
    'appInFlight',
    'maxAppInFlight',
    'rssBytes',
    'heapUsedBytes',
    'distinctNatalCharts',
    'fixturePreparationMs',
  ]);
  return Object.fromEntries(
    Object.entries(after)
      .filter(([key, value]) => typeof value === 'number' && !gauges.has(key))
      .map(([key, value]) => [key, value - (before[key] ?? 0)]),
  );
}

async function snapshots(core, api) {
  const [engine, application] = await Promise.all([
    core.request('snapshot'),
    api.request('snapshot'),
  ]);
  return { engine, application };
}

async function drain(core, api) {
  const deadline = Date.now() + 600000;
  while (Date.now() < deadline) {
    const state = await snapshots(core, api);
    if (!state.engine.active && !state.application.appInFlight) return state;
    console.log(
      `Draining: engine=${state.engine.active}, api=${state.application.appInFlight}`,
    );
    await new Promise((resolve) => setTimeout(resolve, 1000));
  }
  throw new Error('Previous burst did not drain; refusing to mix scenarios');
}

function gitState(directory) {
  // Some local Core checkouts contain an obsolete nested .git pointer.
  for (const candidate of [directory, path.dirname(directory)]) {
    try {
      const run = (...args) =>
        execFileSync('git', ['-C', candidate, ...args], {
          encoding: 'utf8',
          maxBuffer: 100000,
          stdio: ['ignore', 'pipe', 'pipe'],
        }).trim();
      return {
        directory: candidate,
        head: run('rev-parse', 'HEAD'),
        status: run('status', '--short'),
      };
    } catch {
      /* Record the containing source repository when available. */
    }
  }
  return { directory, head: null, status: 'Git metadata unavailable' };
}

async function main() {
  const options = argumentsFrom(process.argv.slice(2));
  if (options.help) {
    console.log(
      'npm run perf:upcoming -- --core-backend /path/to/core-vedic/backend [--concurrency 10,100,1000] [--rounds 3] [--timeout-ms 10000] [--seed 20261016] [--output /path]',
    );
    return;
  }
  const runId = new Date().toISOString().replaceAll(':', '-');
  const output =
    options.output ??
    path.join(backendPath, 'performance-results', `upcoming-${runId}`);
  mkdirSync(output, { recursive: true });
  const report = {
    startedAt: new Date().toISOString(),
    options,
    output,
    environment: {
      node: process.version,
      platform: process.platform,
      arch: process.arch,
      cpu: os.cpus()[0]?.model,
      logicalCpus: os.cpus().length,
      totalMemoryGiB: os.totalmem() / 2 ** 30,
    },
    sources: {
      lifelight: gitState(backendPath),
      core: gitState(options.coreBackendPath),
    },
    workload: {
      mode: 'vedic',
      languages: ['vi', 'en'],
      horizonDays: 30,
      lookbackDays: 14,
      maxCards: 20,
      maxPages: 1,
      resultCache: false,
      databaseWrites: false,
      auth: 'isolated fixture guard',
      identity: 'memory',
      sourceData: 'real existing transit DB, SELECT only',
    },
    scenarios: [],
  };
  const save = () =>
    writeFileSync(
      path.join(output, 'results.json'),
      `${JSON.stringify(report, null, 2)}\n`,
    );
  let core, api;
  let activeUsers = [];
  try {
    core = worker('core', output);
    const fixtureCount =
      options.rounds * options.concurrency.reduce((sum, n) => sum + n, 0) + 1;
    console.log(
      `Preparing ${fixtureCount} distinct real natal charts in memory. Results: ${output}`,
    );
    const engine = await core.request(
      'start',
      {
        kind: 'core',
        coreBackendPath: options.coreBackendPath,
        fixtureCount,
        seed: options.seed,
      },
      900000,
    );
    const fixtures = engine.fixtures.map((fixture, index) => ({
      ...fixture,
      userId: `perf-user-${options.seed}-${index}`,
      mode: 'vedic',
      currentTimezone: fixture.timezone,
      language: index % 2 ? 'en' : 'vi',
    }));
    if (
      new Set(fixtures.map((fixture) => fixture.chartId)).size !==
        fixtureCount ||
      engine.telemetry.distinctNatalCharts !== fixtureCount
    )
      throw new Error('Natal fixtures are not distinct');
    api = worker('api', output);
    const application = await api.request('start', {
      kind: 'api',
      grpcTarget: engine.target,
      fixtures,
      requestTimeoutMs: options.timeoutMs,
    });
    report.preparation = engine.telemetry;
    report.targets = { http: application.url, grpc: engine.target };
    const warmup = await prepareHttpUsers(application.url, [fixtures[0]]);
    activeUsers = warmup.users;
    report.warmup = await runScenario({
      concurrency: 1,
      requestTimeoutMs: options.timeoutMs,
      createUser: () => activeUsers[0],
      callUpcoming,
    });
    closeHttpUsers(activeUsers);
    activeUsers = [];
    if (report.warmup.successCount !== 1 || !report.warmup.results[0].cards)
      throw new Error('Real warmup failed or transit source data is empty');
    await drain(core, api);
    let offset = 1;
    for (const concurrency of options.concurrency) {
      for (let round = 1; round <= options.rounds; round++) {
        const users = fixtures.slice(offset, offset + concurrency);
        offset += concurrency;
        const prepared = await prepareHttpUsers(application.url, users);
        activeUsers = prepared.users;
        const before = await snapshots(core, api);
        console.log(
          `Running ${concurrency} simultaneous users, round ${round}/${options.rounds}`,
        );
        const burstStarted = Date.now();
        const scenario = await runScenario({
          concurrency,
          requestTimeoutMs: options.timeoutMs,
          createUser: (index) => activeUsers[index],
          callUpcoming,
        });
        closeHttpUsers(activeUsers);
        activeUsers = [];
        Object.assign(scenario, {
          round,
          connectionPreparationMs: prepared.prepMs,
          drainStatus: 'pending',
        });
        report.scenarios.push(scenario);
        save();
        const drainStarted = Date.now();
        const after = await drain(core, api);
        Object.assign(scenario, {
          drainStatus: 'complete',
          drainMs: Date.now() - drainStarted,
          serverCompletionElapsedMs: Date.now() - burstStarted,
          telemetryBefore: before,
          telemetryAfter: after,
          engine: delta(before.engine, after.engine),
          application: delta(before.application, after.application),
        });
        scenario.admissionVerified =
          scenario.application.appStarted === concurrency &&
          scenario.engine.engineCalls >= concurrency;
        console.log(
          `Completed: ok=${scenario.successCount}/${scenario.totalRequests}, timeout=${scenario.timeoutCount}, errors=${scenario.errorCount}, p95=${scenario.durationMs.p95.toFixed(1)}ms, ${scenario.observedRps.toFixed(2)} completed/s`,
        );
        save();
        if (!scenario.admissionVerified)
          throw new Error(
            'Not all users reached the real gRPC engine; see admission telemetry',
          );
      }
    }
    report.finalTelemetry = await snapshots(core, api);
    if (
      report.finalTelemetry.engine.rejectedWriteQueries ||
      report.finalTelemetry.application.forbiddenEntityManagerCalls ||
      !report.finalTelemetry.engine.readOnlyVerified
    )
      throw new Error('Read-only isolation invariant failed');
    report.finishedAt = new Date().toISOString();
    report.status = 'complete';
  } catch (error) {
    report.status = 'failed';
    report.failure = String(error?.message ?? error).slice(0, 3000);
    console.error(report.failure);
    process.exitCode = 1;
  } finally {
    closeHttpUsers(activeUsers);
    save();
    writeFileSync(path.join(output, 'report.md'), markdownReport(report));
    const cleanup = await Promise.allSettled([api?.close(), core?.close()]);
    for (const result of cleanup)
      if (result.status === 'rejected')
        console.error(`Worker cleanup: ${result.reason.message}`);
    console.log(`Saved ${path.join(output, 'report.md')}`);
  }
}

function markdownReport(report) {
  const number = (n) => (n == null || !Number.isFinite(n) ? '—' : n.toFixed(2));
  const rows = report.options.concurrency.map((concurrency) => {
    const scenarios = report.scenarios.filter(
      (scenario) => scenario.concurrency === concurrency,
    );
    const results = scenarios.flatMap((scenario) => scenario.results);
    const latency = summarize(results.map((row) => row.durationMs));
    const successes = results.filter((row) => row.status === 'success').length;
    const seconds =
      scenarios.reduce((sum, scenario) => sum + scenario.elapsedMs, 0) / 1000;
    return `| ${concurrency} | ${scenarios.length} | ${successes}/${results.length} | ${results.filter((r) => r.status === 'timeout').length} | ${results.filter((r) => r.status === 'error').length} | ${number(latency.p50)} | ${number(latency.p95)} | ${number(latency.p99)} | ${number(latency.max)} | ${number(results.length / seconds)} | ${number(successes / seconds)} |`;
  });
  return `# Upcoming events — real local performance\n\nRun: ${report.startedAt}. Status: ${report.status}.\n\nReal HTTP Home controller → real Home services → real public-vedic-sdk → local gRPC production handler → production upcoming computation → real transit source SELECTs. Each measured request uses a different natal chart, computed with Swiss Ephemeris into memory before timing. No result cache; no DB writes. PostgreSQL connections enforce default_transaction_read_only=on.\n\n| Concurrent users | Bursts | Success | Client timeouts | Other errors | p50 ms | p95 ms | p99 ms | Max ms | Completed/s | Success/s |\n|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n${rows.join('\n')}\n\nAll-request latency includes failures/timeouts. Successful latency distributions, dispatch delay, pages, raw request durations and per-burst telemetry are in results.json. Completed/s includes failed calls; this is burst throughput, not sustained capacity. Success/s counts only successful requests. Server completion elapsed time includes draining work after client timeouts.\n\n## Scope and limitations\n\n- Same local machine for load generator, HTTP and gRPC (three separate processes); no remote .env gRPC target called.\n- Production auth/rate limiting/identity/chart DB lookup replaced with isolated memory fixture seams. Production upcoming computation, SDK, DTO mapping and pagination execute unchanged.\n- Natal chart creation is outside upcoming latency, matching existing saved-chart reads. Vedic mode, 30-day horizon, 14-day lookback, mixed vi/en, at most 20 cards from one Core RPC, including sparse or empty decks.\n- Result/ORM caches disabled; static templates and PostgreSQL/OS data-page caches remain normal runtime behavior. This is fresh computation, not a cold disk benchmark.\n- Client abort/native deadline does not establish compute cancellation. Each burst drains before the next. No retries.\n- Local measurements do not establish deployed server capacity, network latency, JWT cost, or production DB identity lookup cost.\n\nEnvironment: ${JSON.stringify(report.environment)}\n\n${report.failure ? `Failure: ${report.failure}\n\n` : ''}Telemetry: ${JSON.stringify(report.finalTelemetry ?? report.preparation ?? {})}\n`;
}
