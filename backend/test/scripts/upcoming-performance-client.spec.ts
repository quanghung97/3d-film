// @ts-nocheck
import { jest } from '@jest/globals';
import { spawn } from 'node:child_process';
import { mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import * as grpc from '@grpc/grpc-js';
import * as protoLoader from '@grpc/proto-loader';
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
  it.each(['api', 'remote'])(
    'runs the %s harness with SDK call options and a completed callback',
    async (kind) => {
      const backend = fileURLToPath(new URL('../../', import.meta.url));
      const require = createRequire(import.meta.url);
      const definition = protoLoader.loadSync(
        require.resolve('public-vedic-sdk/proto/interpretation-chat.proto'),
        {
          keepCase: false,
          longs: String,
          enums: String,
          defaults: true,
          oneofs: true,
        },
      );
      const service =
        grpc.loadPackageDefinition(definition).core_vedic.interpretation.v1
          .InterpretationChatService.service;
      const directory = await mkdtemp(
        path.join(tmpdir(), 'upcoming-sdk-options-'),
      );
      const server = new grpc.Server();
      const deadlines = [];
      server.addService(
        { UpcomingTransits: service.UpcomingTransits },
        {
          UpcomingTransits(call, callback) {
            deadlines.push(Number(call.getDeadline()));
            callback(null, {
              cards: [],
              asOfUtc: new Date().toISOString(),
              nextCursor: '',
            });
          },
        },
      );
      try {
        const port = await new Promise<number>((resolve, reject) =>
          server.bindAsync(
            '127.0.0.1:0',
            grpc.ServerCredentials.createInsecure(),
            (error, port) => (error ? reject(error) : resolve(port)),
          ),
        );
        const fixture = {
          userId: 'local-user',
          customerId: 'local-customer',
          chartId: 'local-chart',
          currentTimezone: 'Asia/Ho_Chi_Minh',
          mode: 'western',
          language: 'vi',
        };
        const output = path.join(directory, 'output');
        let args;
        if (kind === 'api') {
          args = [
            '--input-type=module',
            '--eval',
            `
          import assert from 'node:assert/strict';
          import { startApiHarness } from ${JSON.stringify(pathToFileURL(path.join(backend, 'scripts/upcoming-performance-api.mjs')).href)};
          const harness = await startApiHarness({ grpcTarget: '127.0.0.1:${port}', fixtures: [${JSON.stringify(fixture)}], requestTimeoutMs: 3000 });
          try {
            const response = await fetch(harness.url + '/api/v1/home/upcoming-transits', { headers: { 'x-performance-user': 'local-user' } });
            assert.equal(response.status, 200);
            assert.equal(response.headers.get('x-performance-grpc-pages'), '1');
            assert.deepEqual((await response.json()).cards, []);
            assert.equal(harness.telemetry.grpcCalls, 1);
            assert.equal(harness.telemetry.grpcCompleted, 1);
            assert.equal(harness.telemetry.grpcErrors, 0);
          } finally { await harness.close(); }
        `,
          ];
        } else {
          const envFile = path.join(directory, 'local-config');
          const fixtures = path.join(directory, 'fixtures.json');
          await writeFile(
            envFile,
            `GRPC_TARGET_HOST=127.0.0.1\nGRPC_TARGET_PORT=${port}\nGRPC_USE_TLS=false\nPARTNER_API_KEY=local-fixture-only\nVEDIC_GRPC_UNARY_TIMEOUT_MS=3000\n`,
          );
          await writeFile(fixtures, JSON.stringify([fixture]));
          args = [
            'scripts/upcoming-performance-remote.mjs',
            '--env-file',
            envFile,
            '--fixtures',
            fixtures,
            '--output',
            output,
            '--concurrency',
            '10',
          ];
        }
        const result = await new Promise((resolve, reject) => {
          const child = spawn(process.execPath, args, {
            cwd: backend,
            env: { NODE_ENV: 'test' },
            stdio: ['ignore', 'pipe', 'pipe'],
            timeout: 15000,
            killSignal: 'SIGKILL',
          });
          let stderr = '';
          child.stdout.resume();
          child.stderr.on('data', (data) => {
            stderr = (stderr + data).slice(-8192);
          });
          child.once('error', reject);
          child.once('close', (code, signal) =>
            resolve({ code, signal, stderr }),
          );
        });
        if (result.code !== 0)
          throw new Error(`${kind} harness failed: ${result.stderr}`);
        expect(result.signal).toBeNull();
        expect(deadlines).toHaveLength(kind === 'api' ? 1 : 11);
        expect(deadlines.every(Number.isFinite)).toBe(true);
        if (kind === 'remote') {
          const report = JSON.parse(
            await readFile(path.join(output, 'results.json'), 'utf8'),
          );
          expect(report).toMatchObject({
            status: 'complete',
            sdkVersion: '0.2.5',
            smoke: { successCount: 1 },
            telemetry: {
              grpcCalls: 11,
              grpcCallbacks: 11,
              clientCallbacksOutstanding: 0,
            },
          });
          expect(report.scenarios[0]).toMatchObject({
            successCount: 10,
            errorCount: 0,
            timeoutCount: 0,
          });
        }
      } finally {
        server.forceShutdown();
        await rm(directory, { recursive: true, force: true });
      }
    },
    20000,
  );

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
