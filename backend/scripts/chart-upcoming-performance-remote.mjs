import { createHash, randomInt, randomUUID } from 'node:crypto';
import { mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { performance } from 'node:perf_hooks';
import { fileURLToPath } from 'node:url';
import { parseEnv } from 'node:util';
import { runChartUpcomingScenario } from './chart-upcoming-performance-client.mjs';
import { startChartUpcomingApiHarness } from './chart-upcoming-performance-api.mjs';

const backend = fileURLToPath(new URL('../', import.meta.url));
const require = createRequire(import.meta.url);
const safeFailure = (code, status) =>
  Object.assign(new Error('Benchmark operation failed'), { code, status });

function argumentsFrom(argv) {
  if (argv.length === 1 && argv[0] === '--help') return { help: true };
  const options = { mode: 'western', envFile: path.join(backend, '.env') };
  for (let index = 0; index < argv.length; index += 2) {
    const key = argv[index];
    const value = argv[index + 1];
    if (
      !['--concurrency', '--output', '--mode', '--env-file'].includes(key) ||
      !value
    )
      throw new Error('Invalid benchmark arguments');
    if (key === '--concurrency') options.concurrency = Number(value);
    if (key === '--mode') options.mode = value;
    if (key === '--output') options.output = path.resolve(value);
    if (key === '--env-file') options.envFile = path.resolve(value);
  }
  if (
    !options.output ||
    ![1, 5, 10].includes(options.concurrency) ||
    !['vedic', 'western'].includes(options.mode)
  )
    throw new Error(
      'Use --concurrency 1|5|10 --output <fresh-directory> [--mode western|vedic]',
    );
  return options;
}

function configuration(filename) {
  const env = parseEnv(readFileSync(filename, 'utf8'));
  const rest = new URL(env.REST_TARGET_BASE_URL);
  const host = env.GRPC_TARGET_HOST?.trim();
  const port = Number(env.GRPC_TARGET_PORT ?? 443);
  const tls = (env.GRPC_USE_TLS ?? 'true').toLowerCase();
  const restTimeoutMs = Number(env.VEDIC_REST_TIMEOUT_MS ?? 30000);
  const grpcTimeoutMs = Number(env.VEDIC_GRPC_UNARY_TIMEOUT_MS ?? 30000);
  if (
    !['https:', 'http:'].includes(rest.protocol) ||
    rest.username ||
    rest.password ||
    rest.search ||
    rest.hash ||
    !env.PARTNER_API_KEY?.trim() ||
    !host ||
    /[\s/@?#]/.test(host) ||
    !Number.isInteger(port) ||
    port < 1 ||
    port > 65535 ||
    !['true', 'false'].includes(tls) ||
    [restTimeoutMs, grpcTimeoutMs].some(
      (value) =>
        !Number.isSafeInteger(value) || value < 1 || value > 2147482647,
    )
  )
    throw new Error('Invalid benchmark configuration');
  return {
    restBaseUrl: rest.href.replace(/\/+$/, ''),
    partnerApiKey: env.PARTNER_API_KEY,
    restTimeoutMs,
    grpcHost: host,
    grpcPort: port,
    grpcUseTls: tls === 'true',
    grpcTimeoutMs,
  };
}

function loadRest(config) {
  process.env.TS_NODE_PROJECT = path.join(backend, 'tsconfig.json');
  require('ts-node/register/transpile-only');
  require('tsconfig-paths/register');
  require('reflect-metadata');
  const {
    VedicRestClient,
  } = require('../src/modules/vedic/services/vedic-rest-client.service');
  return new VedicRestClient({
    vedic: {
      restBaseUrl: config.restBaseUrl,
      partnerApiKey: config.partnerApiKey,
      restTimeoutMs: config.restTimeoutMs,
    },
  });
}

function inputs(concurrency, mode) {
  const pad = (value) => String(value).padStart(2, '0');
  return Array.from({ length: concurrency }, (_, index) => ({
    userId: randomUUID(),
    customerId: null,
    chartId: null,
    mode,
    language: 'vi',
    currentTimezone: 'Asia/Ho_Chi_Minh',
    name: `perf-chart-upcoming-${new Date().toISOString().slice(0, 10)}-${randomUUID()}`,
    input: {
      date: `${1980 + index}-${pad(randomInt(1, 13))}-${pad(randomInt(1, 29))}`,
      time: `${pad(randomInt(0, 24))}:${pad(randomInt(0, 60))}:${pad(randomInt(0, 60))}`,
      place: 'synthetic-performance-Ho-Chi-Minh',
      latitude: 10.7769 + randomInt(-1000, 1001) / 100000,
      longitude: 106.7009 + randomInt(-1000, 1001) / 100000,
      timezone: 'Asia/Ho_Chi_Minh',
      gender: 'other',
      mode,
    },
    chartState: 'not-sent',
    upcomingState: 'not-sent',
  }));
}

function normalizeFailure(error) {
  const timedOut =
    error?.status === 504 ||
    ['TimeoutError', 'AbortError', 'VedicGrpcTimeoutError'].includes(
      error?.name,
    );
  return safeFailure(
    timedOut ? 'CLIENT_TIMEOUT' : 'UPSTREAM_ERROR',
    error?.status,
  );
}

async function readUpcoming(harness, user, chart, timeoutMs) {
  if (chart.customerId !== user.customerId || chart.chartId !== user.chartId)
    throw safeFailure('ID_MISMATCH');
  const started = performance.now();
  let response;
  let body;
  try {
    response = await fetch(
      `${harness.url}/api/v1/home/upcoming-transits?language=vi`,
      {
        headers: { 'x-performance-user': user.userId },
        redirect: 'error',
        signal: AbortSignal.timeout(timeoutMs + 1000),
      },
    );
    body = await response.json();
  } catch (error) {
    throw normalizeFailure(error);
  }
  if (!response.ok) {
    const timedOut =
      user.grpcTimedOut === true ||
      user.grpcStatus === 4 ||
      (user.grpcStatus == null &&
        performance.now() - started >= timeoutMs - 100);
    throw safeFailure(
      timedOut ? 'CLIENT_TIMEOUT' : 'UPSTREAM_ERROR',
      response.status,
    );
  }
  if (
    !Array.isArray(body?.cards) ||
    typeof body.asOf !== 'string' ||
    typeof body.empty !== 'boolean' ||
    body.cards.length > 20 ||
    user.grpcCalls !== 1 ||
    user.grpcStatus !== 0 ||
    user.mappingFailure
  )
    throw safeFailure('INVALID_RESPONSE', response.status);
  return { cards: body.cards.length, pages: user.grpcCalls };
}

function markdown(report) {
  const seconds = (value) =>
    typeof value === 'number' ? (value / 1000).toFixed(3) : 'n/a';
  const scenario = report.scenario;
  const rows = scenario
    ? [
        ['Tạo chart', scenario.chart],
        ['Upcoming qua Home HTTP', scenario.upcoming],
        ['Tổng chart → upcoming', scenario.total],
      ].map(
        ([name, stage]) =>
          `| ${name} | ${seconds(stage.successDurationMs.min)} | ${seconds(stage.successDurationMs.mean)} | ${seconds(stage.successDurationMs.p50)} | ${seconds(stage.successDurationMs.p95)} | ${seconds(stage.successDurationMs.max)} |`,
      )
    : [];
  return `# Lifelight: tạo chart rồi đọc Upcoming Events\n\nBắt đầu UTC: ${report.startedAt}. Kết thúc: ${report.finishedAt}. Trạng thái: ${report.status}.\n\nMột lượt riêng với ${report.concurrency} user đồng thời. Mode ${report.mode}; VI; Asia/Ho_Chi_Minh. Mỗi user có customer riêng, tạo chart mới, sau đó gọi Home ngay cho chính chart đó; không chờ user khác tạo chart xong.\n\nThành công toàn chuỗi: ${scenario?.successCount ?? 0}/${report.concurrency}; timeout ${scenario?.timeoutCount ?? 0}; lỗi ${scenario?.errorCount ?? 0}; upcoming bị bỏ qua ${scenario?.skippedUpcomingCount ?? report.concurrency}. Burst hoàn tất sau ${seconds(scenario?.elapsedMs)} giây.\n\n| Bước | Min s | Trung bình s | p50 s | p95 s | Max s |\n|---|---:|---:|---:|---:|---:|\n${rows.join('\n')}\n\nTất cả latency trong bảng chỉ gồm mẫu thành công của từng bước; mẫu lỗi/timeout và thời gian client kết thúc chờ nằm riêng trong results.json. Latency client có tính cả checkpoint manifest private đồng bộ của harness. Tổng latency được đo trực tiếp trên từng chuỗi, không cộng percentile giữa hai bước.\n\nĐích REST: ${report.target.rest}; gRPC: ${report.target.grpc}; TLS ${report.target.tls}. Deadline riêng: chart ${report.timeouts.chartMs} ms, upcoming ${report.timeouts.upcomingMs} ms. Horizon 30 ngày; một RPC, không cursor/retry/smoke.\n\nCustomer setup nằm ngoài thời gian chart → upcoming: ${report.setup.customerPosts} POST, thành công ${report.setup.successCount}, ${seconds(report.setup.elapsedMs)} giây. Đã xác nhận ${report.records.customers} customer và ${report.records.charts} chart mới. Dữ liệu test được giữ lại; ID/name/birth input chỉ nằm trong manifest.private.json, quyền 0600. Không tự xóa hoặc gửi email.\n\nĐo code VedicRestClient thật của Lifelight, REST Core thật có lưu chart, rồi HTTP HomeController → HomeService → UpcomingTransitsService → VedicGrpcClient → SDK → gRPC Core thật. HTTP Home chạy loopback tại máy benchmark. JWT và truy vấn identity/BirthData của Lifelight được thay bằng fixture RAM; không bao gồm DB ghi onboarding, production HTTP/TLS/JWT/rate limit hoặc render mobile. Harness giới hạn native gRPC deadline theo ngân sách benchmark và giữ deadline sớm hơn do production wrapper chuyển tiếp.\n\nKhông xác minh revision deploy, cache, CPU/replica, autoscale hoặc server drain. Một burst mỗi mức tải; không suy ra công suất duy trì. Mức 1 user chỉ có một mẫu. Các lần dùng chart/birth input mới.\n\nEvidence: [results.json](results.json). Latency từng user, count RPC, concurrency và kiểm tra chart/customer ID nằm trong JSON đã loại thông tin riêng tư.\n`;
}

async function main() {
  const options = argumentsFrom(process.argv.slice(2));
  if (options.help) {
    console.log(
      'Usage: node scripts/chart-upcoming-performance-remote.mjs --concurrency 1|5|10 --output <fresh-directory> [--mode western|vedic] [--env-file <path>]\nCreates one synthetic customer per user outside timing, then exactly one fresh chart -> Home upcoming chain per user. Persists test records. One run only; no retries, chart smoke, continuation calls or cleanup. --help is offline.',
    );
    return;
  }
  const config = configuration(options.envFile);
  mkdirSync(path.dirname(options.output), { recursive: true });
  mkdirSync(options.output, { mode: 0o700 });
  const users = inputs(options.concurrency, options.mode);
  const manifest = {
    purpose:
      'Authorized synthetic chart -> upcoming performance measurement; retained records',
    users,
  };
  const checkpoint = () => {
    const temporary = path.join(options.output, '.manifest.private.tmp');
    writeFileSync(temporary, JSON.stringify(manifest, null, 2) + '\n', {
      mode: 0o600,
    });
    renameSync(temporary, path.join(options.output, 'manifest.private.json'));
  };
  const report = {
    startedAt: new Date().toISOString(),
    status: 'preparing',
    concurrency: options.concurrency,
    mode: options.mode,
    target: {
      rest: config.restBaseUrl,
      grpc: `${config.grpcHost}:${config.grpcPort}`,
      tls: config.grpcUseTls || config.grpcPort === 443,
    },
    timeouts: {
      chartMs: config.restTimeoutMs,
      upcomingMs: config.grpcTimeoutMs,
    },
    setup: { customerPosts: 0, successCount: 0, elapsedMs: 0, results: [] },
    chartPosts: 0,
    scenario: null,
    records: { customers: 0, charts: 0 },
    scope:
      'Real Lifelight chart REST client -> local Home HTTP -> real Lifelight Home/Upcoming/SDK -> remote Core; fixture JWT and identity ORM; customer setup excluded',
    retries: 0,
    smokeCalls: 0,
  };
  let harness;
  try {
    report.sdkVersion = require('public-vedic-sdk/package.json').version;
    if (report.sdkVersion !== '0.2.5') throw safeFailure('INVALID_RESPONSE');
    const sources = {
      runner: 'scripts/chart-upcoming-performance-client.mjs',
      remote: 'scripts/chart-upcoming-performance-remote.mjs',
      http: 'scripts/chart-upcoming-performance-api.mjs',
      rest: 'src/modules/vedic/services/vedic-rest-client.service.ts',
      grpc: 'src/modules/vedic/services/vedic-grpc-client.service.ts',
      upcoming: 'src/modules/home/services/upcoming-transits.service.ts',
      homeController: 'src/modules/home/controllers/home.controller.ts',
      homeService: 'src/modules/home/services/home.service.ts',
      sdk: require.resolve('public-vedic-sdk/dist/client.js'),
    };
    report.sourceSha256 = Object.fromEntries(
      Object.entries(sources).map(([key, filename]) => [
        key,
        createHash('sha256')
          .update(readFileSync(path.resolve(backend, filename)))
          .digest('hex'),
      ]),
    );
    checkpoint();
    const rest = loadRest(config);
    const setupStarted = performance.now();
    for (const [userIndex, user] of users.entries()) {
      report.setup.customerPosts++;
      user.customerState = 'dispatch-planned';
      checkpoint();
      const started = performance.now();
      try {
        user.customerId = await rest.findOrCreateCustomer({
          name: user.name,
          gender: 'other',
        });
        if (typeof user.customerId !== 'string' || !user.customerId.trim())
          throw safeFailure('INVALID_RESPONSE');
        user.customerState = 'success';
        report.setup.successCount++;
        report.setup.results.push({
          userIndex,
          status: 'success',
          durationMs: performance.now() - started,
        });
      } catch (error) {
        user.customerState = 'failed';
        report.setup.results.push({
          userIndex,
          status: 'error',
          durationMs: performance.now() - started,
          errorCode: normalizeFailure(error).code,
        });
        checkpoint();
        break;
      }
      checkpoint();
    }
    report.setup.elapsedMs = performance.now() - setupStarted;
    if (report.setup.successCount !== options.concurrency) {
      report.status = 'customer-setup-failed';
    } else {
      harness = await startChartUpcomingApiHarness({
        config,
        users: new Map(users.map((user) => [user.userId, user])),
      });
      for (const user of users) user.chartState = 'dispatch-planned';
      checkpoint();
      console.log(
        JSON.stringify({
          status: 'running',
          concurrency: options.concurrency,
          setupCustomers: report.setup.successCount,
        }),
      );
      report.scenario = await runChartUpcomingScenario({
        users,
        createChart: async (user) => {
          report.chartPosts++;
          try {
            const chart = await harness.rest.createChart({
              customerId: user.customerId,
              ...user.input,
            });
            if (typeof chart?.id === 'string' && chart.id.trim())
              user.chartId = chart.id;
            user.chartResponseConfirmed = !!user.chartId;
            if (
              !user.chartId ||
              !Array.isArray(chart.result?.houses) ||
              chart.result.houses.length === 0 ||
              chart.result.mode !== user.mode
            )
              throw safeFailure('INVALID_RESPONSE');
            user.chartState = 'success';
            checkpoint();
            return { customerId: user.customerId, chartId: user.chartId };
          } catch (error) {
            user.chartState = 'failed';
            checkpoint();
            throw error?.code === 'INVALID_RESPONSE'
              ? error
              : normalizeFailure(error);
          }
        },
        callUpcoming: async (user, chart) => {
          user.upcomingState = 'dispatch-planned';
          try {
            const response = await readUpcoming(
              harness,
              user,
              chart,
              config.grpcTimeoutMs,
            );
            user.upcomingState = 'success';
            return response;
          } catch (error) {
            user.upcomingState = 'failed';
            throw error;
          } finally {
            checkpoint();
          }
        },
      });
      report.status =
        report.scenario.successCount === options.concurrency
          ? 'complete'
          : 'complete-with-errors';
      report.identityChecks = {
        distinctCustomers: new Set(users.map((user) => user.customerId)).size,
        distinctCreatedCharts: new Set(
          users.map((user) => user.chartId).filter(Boolean),
        ).size,
      };
    }
  } catch {
    report.status = 'failed';
    report.failure =
      'Configuration, harness or evidence operation failed; private details omitted';
  } finally {
    await harness?.close();
    report.telemetry = harness?.telemetry ?? null;
    report.records = {
      customers: new Set(users.map((user) => user.customerId).filter(Boolean))
        .size,
      charts: new Set(
        users
          .filter((user) => user.chartResponseConfirmed)
          .map((user) => user.chartId),
      ).size,
    };
    report.finishedAt = new Date().toISOString();
    manifest.finishedAt = report.finishedAt;
    checkpoint();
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
      concurrency: report.concurrency,
      success: report.scenario?.successCount ?? 0,
      chartPosts: report.chartPosts,
      grpcCalls: report.telemetry?.grpcCalls ?? 0,
      output: options.output,
    }),
  );
  if (report.status !== 'complete') process.exitCode = 1;
}

await main().catch(() => {
  console.error(
    'Benchmark could not complete; inspect saved evidence before any new run. Private error details omitted.',
  );
  process.exitCode = 1;
});
