// @ts-nocheck
import { createHash } from 'node:crypto';
import { spawn } from 'node:child_process';
import { mkdtemp, readFile, rm, stat, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { createRequire } from 'node:module';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import * as grpc from '@grpc/grpc-js';
import * as protoLoader from '@grpc/proto-loader';

const backend = fileURLToPath(new URL('../../', import.meta.url));
const require = createRequire(import.meta.url);
const proto =
  require.resolve('public-vedic-sdk/proto/interpretation-chat.proto');
const definition = protoLoader.loadSync(proto, {
  keepCase: false,
  longs: String,
  enums: String,
  defaults: true,
  oneofs: true,
});
const service =
  grpc.loadPackageDefinition(definition).core_vedic.interpretation.v1
    .InterpretationChatService.service;

async function runLocalScenario({
  concurrency = 5,
  failChart = false,
  grpcDelayMs = 0,
  grpcTimeoutMs = 3000,
} = {}) {
  const directory = await mkdtemp(
    path.join(tmpdir(), 'chart-upcoming-offline-'),
  );
  const customers = new Map();
  const charts = new Map();
  const restRequests = [];
  const rpcRequests = [];
  const events = [];
  const violations = [];
  const pendingCharts = [];
  const timers = new Set();
  const apiKey = 'offline-private-partner-key';
  let chartInFlight = 0;
  let maxChartInFlight = 0;
  const grpcServer = new grpc.Server();
  grpcServer.addService(
    { UpcomingTransits: service.UpcomingTransits },
    {
      UpcomingTransits(call, callback) {
        const request = call.request;
        rpcRequests.push(request);
        events.push({ type: 'rpc', chartId: request.chartId });
        if (
          !customers.has(request.customerId) ||
          charts.get(request.chartId)?.customerId !== request.customerId
        )
          violations.push(
            'RPC did not use an existing matching chart and customer',
          );
        if (
          request.mode !== 'western' ||
          request.horizonDays !== 30 ||
          request.cursor ||
          request.language !== 'vi' ||
          request.currentTimezone !== 'Asia/Ho_Chi_Minh' ||
          Object.hasOwn(request, 'lookbackDays')
        )
          violations.push('Unexpected RPC options');
        if (call.metadata.get('authorization')[0] !== `Bearer ${apiKey}`)
          violations.push('Unexpected RPC authorization');
        const respond = () =>
          callback(null, {
            cards: [],
            asOfUtc: new Date().toISOString(),
            nextCursor: '',
          });
        if (!grpcDelayMs) return respond();
        const timer = setTimeout(() => {
          timers.delete(timer);
          respond();
        }, grpcDelayMs);
        timers.add(timer);
        call.on('cancelled', () => {
          clearTimeout(timer);
          timers.delete(timer);
        });
      },
    },
  );
  const restServer = createServer(async (request, response) => {
    try {
      let raw = '';
      for await (const chunk of request) raw += chunk;
      const body = JSON.parse(raw || '{}');
      restRequests.push({ method: request.method, url: request.url, body });
      response.setHeader('content-type', 'application/json');
      if (request.headers.authorization !== `Bearer ${apiKey}`)
        violations.push('Unexpected REST authorization');
      if (
        request.method === 'POST' &&
        request.url === '/api/v1/partner/customers'
      ) {
        const id = `offline-private-customer-${customers.size}`;
        customers.set(id, body);
        response.end(JSON.stringify({ id }));
      } else if (
        request.method === 'POST' &&
        request.url === '/api/v1/partner/charts'
      ) {
        const id = `offline-private-chart-${pendingCharts.length}`;
        if (!customers.has(body.customerId))
          violations.push('Chart customer does not exist');
        events.push({ type: 'chart', chartId: id });
        maxChartInFlight = Math.max(maxChartInFlight, ++chartInFlight);
        pendingCharts.push({ id, body, response });
        if (pendingCharts.length === concurrency) {
          for (const pending of pendingCharts) {
            chartInFlight--;
            if (failChart) {
              pending.response.statusCode = 500;
              pending.response.end(
                JSON.stringify({ error: 'offline-private-failure' }),
              );
            } else {
              charts.set(pending.id, pending.body);
              pending.response.end(
                JSON.stringify({
                  id: pending.id,
                  result: {
                    mode: pending.body.mode,
                    houses: [{ planets: [] }],
                  },
                }),
              );
            }
          }
        }
      } else {
        violations.push('Unexpected REST operation');
        response.statusCode = 404;
        response.end('{}');
      }
    } catch {
      violations.push('Invalid local REST request');
      response.statusCode = 500;
      response.end('{}');
    }
  });
  try {
    await new Promise((resolve, reject) => {
      restServer.once('error', reject);
      restServer.listen(0, '127.0.0.1', resolve);
    });
    const grpcPort = await new Promise((resolve, reject) =>
      grpcServer.bindAsync(
        '127.0.0.1:0',
        grpc.ServerCredentials.createInsecure(),
        (error, port) => (error ? reject(error) : resolve(port)),
      ),
    );
    const envFile = path.join(directory, 'local-test-config');
    const output = path.join(directory, 'output');
    await writeFile(
      envFile,
      [
        `REST_TARGET_BASE_URL=http://127.0.0.1:${restServer.address().port}/api/v1`,
        `PARTNER_API_KEY=${apiKey}`,
        'GRPC_TARGET_HOST=127.0.0.1',
        `GRPC_TARGET_PORT=${grpcPort}`,
        'GRPC_USE_TLS=false',
        'VEDIC_REST_TIMEOUT_MS=3000',
        `VEDIC_GRPC_UNARY_TIMEOUT_MS=${grpcTimeoutMs}`,
      ].join('\n'),
      { mode: 0o600 },
    );
    const child = await new Promise((resolve, reject) => {
      const process = spawn(
        globalThis.process.execPath,
        [
          'scripts/chart-upcoming-performance-remote.mjs',
          '--concurrency',
          String(concurrency),
          '--mode',
          'western',
          '--env-file',
          envFile,
          '--output',
          output,
        ],
        {
          cwd: backend,
          env: { NODE_ENV: 'test' },
          stdio: ['ignore', 'pipe', 'pipe'],
          timeout: 30000,
          killSignal: 'SIGKILL',
        },
      );
      let stdout = '';
      let stderr = '';
      process.stdout.on('data', (data) => {
        stdout = (stdout + data).slice(-65536);
      });
      process.stderr.on('data', (data) => {
        stderr = (stderr + data).slice(-65536);
      });
      process.once('error', reject);
      process.once('close', (code, signal) =>
        resolve({ code, signal, stdout, stderr }),
      );
    });
    const resultsText = await readFile(
      path.join(output, 'results.json'),
      'utf8',
    );
    const manifest = JSON.parse(
      await readFile(path.join(output, 'manifest.private.json'), 'utf8'),
    );
    return {
      child,
      report: JSON.parse(resultsText),
      resultsText,
      manifest,
      manifestMode:
        (await stat(path.join(output, 'manifest.private.json'))).mode & 0o777,
      customers,
      charts,
      restRequests,
      rpcRequests,
      events,
      violations,
      maxChartInFlight,
      apiKey,
    };
  } finally {
    for (const timer of timers) clearTimeout(timer);
    grpcServer.forceShutdown();
    restServer.closeAllConnections();
    await new Promise((resolve) => restServer.close(resolve));
    await rm(directory, { recursive: true, force: true });
  }
}

describe('chart and upcoming remote CLI with loopback Core', () => {
  it('runs five actual chart -> Home HTTP -> SDK chains with sanitized evidence', async () => {
    const result = await runLocalScenario();
    expect(result.child).toMatchObject({ code: 0, signal: null });
    expect(result.violations).toEqual([]);
    expect(result.customers.size).toBe(5);
    expect(result.charts.size).toBe(5);
    expect(result.restRequests).toHaveLength(10);
    expect(result.rpcRequests).toHaveLength(5);
    expect(result.maxChartInFlight).toBe(5);
    expect(result.manifestMode).toBe(0o600);
    expect(result.report).toMatchObject({
      status: 'complete',
      concurrency: 5,
      mode: 'western',
      retries: 0,
      smokeCalls: 0,
      chartPosts: 5,
      setup: { customerPosts: 5, successCount: 5 },
      records: { customers: 5, charts: 5 },
      identityChecks: { distinctCustomers: 5, distinctCreatedCharts: 5 },
      telemetry: {
        grpcCalls: 5,
        grpcCallbacks: 5,
        grpcErrors: 0,
        idMatchChecks: 5,
        idMismatchCount: 0,
        forbiddenOrmCalls: 0,
      },
      scenario: {
        successCount: 5,
        errorCount: 0,
        timeoutCount: 0,
        maxInFlightChart: 5,
        upcoming: { successCount: 5 },
      },
    });
    const { sourceSha256 } = result.report;
    expect(Object.keys(sourceSha256)).toHaveLength(9);
    for (const hash of Object.values(sourceSha256))
      expect(hash).toMatch(/^[a-f0-9]{64}$/);
    expect(sourceSha256.http).toBe(
      createHash('sha256')
        .update(
          await readFile(
            path.join(backend, 'scripts/chart-upcoming-performance-api.mjs'),
          ),
        )
        .digest('hex'),
    );
    expect(
      new Set(result.rpcRequests.map((request) => request.chartId)).size,
    ).toBe(5);
    for (const request of result.rpcRequests) {
      const chartEvent = result.events.findIndex(
        (event) => event.type === 'chart' && event.chartId === request.chartId,
      );
      const rpcEvent = result.events.findIndex(
        (event) => event.type === 'rpc' && event.chartId === request.chartId,
      );
      expect(chartEvent).toBeGreaterThanOrEqual(0);
      expect(rpcEvent).toBeGreaterThan(chartEvent);
    }
    expect(
      result.report.scenario.results.every(
        (row) => row.upcoming.cards === 0 && row.upcoming.pages === 1,
      ),
    ).toBe(true);
    for (const user of result.manifest.users) {
      for (const privateValue of [
        user.userId,
        user.customerId,
        user.chartId,
        user.name,
        user.input.date,
      ])
        expect(result.resultsText).not.toContain(privateValue);
      // Birth time can coincidentally match a public report timestamp.
      expect(JSON.stringify(result.report.scenario)).not.toContain(
        user.input.time,
      );
    }
    expect(result.resultsText).not.toContain(result.apiKey);
    expect(result.resultsText).not.toContain('offline-private-');
  }, 40000);

  it('does not dispatch upcoming or retry after chart HTTP 500', async () => {
    const result = await runLocalScenario({ concurrency: 1, failChart: true });
    expect(result.child).toMatchObject({ code: 1, signal: null });
    expect(result.violations).toEqual([]);
    expect(result.restRequests).toHaveLength(2);
    expect(result.rpcRequests).toHaveLength(0);
    expect(result.report).toMatchObject({
      status: 'complete-with-errors',
      chartPosts: 1,
      retries: 0,
      smokeCalls: 0,
      records: { customers: 1, charts: 0 },
      telemetry: { grpcCalls: 0, idMatchChecks: 0 },
      scenario: {
        successCount: 0,
        errorCount: 1,
        timeoutCount: 0,
        skippedUpcomingCount: 1,
      },
    });
    expect(result.report.scenario.results[0].upcoming.status).toBe('skipped');
    expect(result.resultsText).not.toContain('offline-private-');
  }, 40000);

  it('counts a native gRPC deadline as one timeout with one settled callback', async () => {
    const result = await runLocalScenario({
      concurrency: 1,
      grpcTimeoutMs: 200,
      grpcDelayMs: 1000,
    });
    expect(result.child).toMatchObject({ code: 1, signal: null });
    expect(result.violations).toEqual([]);
    expect(result.restRequests).toHaveLength(2);
    expect(result.rpcRequests).toHaveLength(1);
    expect(result.report).toMatchObject({
      status: 'complete-with-errors',
      chartPosts: 1,
      telemetry: {
        grpcCalls: 1,
        grpcCallbacks: 1,
        grpcErrors: 1,
        grpcInFlight: 0,
      },
      scenario: {
        successCount: 0,
        errorCount: 0,
        timeoutCount: 1,
        skippedUpcomingCount: 0,
      },
    });
    expect(result.report.scenario.results[0].upcoming).toMatchObject({
      status: 'timeout',
      errorCode: 'CLIENT_TIMEOUT',
    });
  }, 40000);
});
