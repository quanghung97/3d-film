import { createHash, randomInt, randomUUID } from 'node:crypto';
import { mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { performance } from 'node:perf_hooks';
import { fileURLToPath } from 'node:url';
import { parseEnv } from 'node:util';
import { summarize } from './upcoming-performance-client.mjs';

const backend = fileURLToPath(new URL('../', import.meta.url));
const concurrency = 10;
const isRecord = (value) =>
  value !== null && typeof value === 'object' && !Array.isArray(value);
const hasId = (value) =>
  isRecord(value) && typeof value.id === 'string' && !!value.id.trim();

function argumentsFrom(argv) {
  if (argv.length === 1 && argv[0] === '--help') return { help: true };
  const options = {};
  for (let index = 0; index < argv.length; index += 2) {
    if (
      !['--output', '--env-file'].includes(argv[index]) ||
      !argv[index + 1]?.trim()
    )
      throw new Error(
        'Use --output <fresh-directory> [--env-file <path>] or --help',
      );
    options[argv[index] === '--output' ? 'output' : 'envFile'] = path.resolve(
      argv[index + 1],
    );
  }
  if (!options.output) throw new Error('--output is required');
  return options;
}

function configuration(envFile = path.join(backend, '.env')) {
  const env = parseEnv(readFileSync(envFile, 'utf8'));
  const url = new URL(env.REST_TARGET_BASE_URL?.trim());
  if (
    !['http:', 'https:'].includes(url.protocol) ||
    url.username ||
    url.password ||
    url.search ||
    url.hash ||
    !env.PARTNER_API_KEY?.trim()
  )
    throw new Error('Invalid REST target or partner key');
  const timeoutMs = Number(env.VEDIC_REST_TIMEOUT_MS ?? 30000);
  if (
    !Number.isSafeInteger(timeoutMs) ||
    timeoutMs < 1 ||
    timeoutMs > 2147483647
  )
    throw new Error('Invalid REST timeout');
  return {
    baseUrl: url.href.replace(/\/+$/, ''),
    key: env.PARTNER_API_KEY,
    timeoutMs,
  };
}

function birthInputs() {
  const locations = [
    [10.7769, 106.7009, 'Asia/Ho_Chi_Minh'],
    [13.7563, 100.5018, 'Asia/Bangkok'],
    [1.3521, 103.8198, 'Asia/Singapore'],
    [35.6762, 139.6503, 'Asia/Tokyo'],
    [-33.8688, 151.2093, 'Australia/Sydney'],
    [51.5074, -0.1278, 'Europe/London'],
    [40.7128, -74.006, 'America/New_York'],
    [34.0522, -118.2437, 'America/Los_Angeles'],
    [48.8566, 2.3522, 'Europe/Paris'],
    [19.076, 72.8777, 'Asia/Kolkata'],
  ];
  const firstYear = randomInt(1970, 1991);
  const pad = (value) => String(value).padStart(2, '0');
  return locations.map(([latitude, longitude, timezone], index) => {
    new Intl.DateTimeFormat('en', { timeZone: timezone });
    return {
      date: `${firstYear + index}-${pad(randomInt(1, 13))}-${pad(randomInt(1, 29))}`,
      time: `${pad(10 + index)}:${pad(randomInt(0, 60))}:${pad(randomInt(0, 60))}`,
      place: `perf-location-${index + 1}`,
      latitude: Number((latitude + randomInt(-300, 301) / 10000).toFixed(4)),
      longitude: Number((longitude + randomInt(-300, 301) / 10000).toFixed(4)),
      timezone,
      gender: 'male',
      mode: 'vedic',
    };
  });
}

function validChart(value) {
  if (!hasId(value) || !isRecord(value.result)) return false;
  const result = value.result;
  if (result.mode !== undefined && result.mode !== 'vedic') return false;
  return (
    Array.isArray(result.houses) &&
    result.houses.length > 0 &&
    result.houses.every(
      (house) =>
        isRecord(house) &&
        Array.isArray(house.planets) &&
        house.planets.every(isRecord),
    ) &&
    result.houses.some((house) => house.planets.length > 0)
  );
}

async function post(config, endpoint, body, validate) {
  const started = performance.now();
  const signal = AbortSignal.timeout(config.timeoutMs);
  const row = {
    status: 'error',
    httpStatus: null,
    ttfbMs: null,
    bodyBytes: null,
    responseShapeFailure: false,
    idReceived: false,
    creationConfirmedFromResponse: false,
  };
  let id;
  try {
    const response = await fetch(`${config.baseUrl}${endpoint}`, {
      method: 'POST',
      redirect: 'error',
      headers: {
        Authorization: `Bearer ${config.key}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(body),
      signal,
    });
    row.httpStatus = response.status;
    row.ttfbMs = performance.now() - started;
    const bytes = await response.arrayBuffer();
    row.bodyBytes = bytes.byteLength;
    let json;
    try {
      json = JSON.parse(Buffer.from(bytes).toString('utf8'));
    } catch {
      row.responseShapeFailure = response.ok;
    }
    if (hasId(json)) {
      id = json.id;
      row.idReceived = true;
      row.creationConfirmedFromResponse = response.ok;
    }
    const valid = response.ok && validate(json);
    if (signal.aborted || performance.now() - started >= config.timeoutMs) {
      row.status = 'timeout';
      row.errorCode = 'CLIENT_TIMEOUT';
    } else if (!response.ok) {
      row.errorCode = 'HTTP_ERROR';
    } else if (!valid) {
      row.responseShapeFailure = true;
      row.errorCode = 'RESPONSE_SHAPE_ERROR';
    } else {
      row.status = 'success';
    }
  } catch {
    row.status = signal.aborted ? 'timeout' : 'error';
    row.errorCode = signal.aborted ? 'CLIENT_TIMEOUT' : 'REQUEST_FAILED';
  }
  row.durationMs = performance.now() - started;
  return { row, id };
}

function scenarioSummary(rows, elapsedMs, maxInFlight) {
  const successful = rows.filter((row) => row.status === 'success');
  return {
    concurrency,
    totalRequests: rows.length,
    successCount: successful.length,
    timeoutCount: rows.filter((row) => row.status === 'timeout').length,
    errorCount: rows.filter((row) => row.status === 'error').length,
    responseShapeFailureCount: rows.filter((row) => row.responseShapeFailure)
      .length,
    maxInFlight,
    elapsedMs,
    durationMs: summarize(rows.map((row) => row.durationMs)),
    successDurationMs: summarize(successful.map((row) => row.durationMs)),
    dispatchDelayMs: summarize(rows.map((row) => row.dispatchDelayMs)),
    ttfbMs: summarize(rows.map((row) => row.ttfbMs).filter(Number.isFinite)),
    bodyBytes: summarize(
      rows.map((row) => row.bodyBytes).filter(Number.isFinite),
    ),
    httpStatuses: Object.fromEntries(
      [...new Set(rows.map((row) => row.httpStatus ?? 'not-received'))].map(
        (status) => [
          status,
          rows.filter((row) => (row.httpStatus ?? 'not-received') === status)
            .length,
        ],
      ),
    ),
    results: rows,
  };
}

function markdown(report) {
  const number = (value) =>
    typeof value === 'number' ? value.toFixed(2) : 'không xác định';
  const localStartedAt = new Intl.DateTimeFormat('vi-VN', {
    timeZone: 'Asia/Ho_Chi_Minh',
    dateStyle: 'short',
    timeStyle: 'long',
  }).format(new Date(report.startedAt));
  const burst = report.scenario;
  return `# Đo tạo chart Vedic qua REST Core\n\nBắt đầu: ${localStartedAt} (Asia/Ho_Chi_Minh; UTC: ${report.startedAt}). Trạng thái: ${report.status}. Đích: ${report.target ?? 'chưa xác định'}.\n\nMột customer test được tạo ngoài thời gian burst; không gửi email. Burst cố định 10 POST /partner/charts, mỗi request có bộ birth input khác nhau. Không retry, không smoke create-chart, không follow redirect hoặc tự xóa dữ liệu.\n\n| Request chart đã gửi | Thành công | Timeout | Lỗi khác | Max client in flight |\n|---:|---:|---:|---:|---:|\n| ${burst?.totalRequests ?? 0} | ${burst?.successCount ?? 0} | ${burst?.timeoutCount ?? 0} | ${burst?.errorCount ?? 0} | ${burst?.maxInFlight ?? 0} |\n\n| Loại latency | Số mẫu | p50 ms | p95 ms | Max ms |\n|---|---:|---:|---:|---:|\n| Response hợp lệ thành công | ${burst?.successDurationMs.count ?? 0} | ${number(burst?.successDurationMs.p50)} | ${number(burst?.successDurationMs.p95)} | ${number(burst?.successDurationMs.max)} |\n| Toàn attempt, gồm timeout/lỗi | ${burst?.durationMs.count ?? 0} | ${number(burst?.durationMs.p50)} | ${number(burst?.durationMs.p95)} | ${number(burst?.durationMs.max)} |\n\nCustomer xác nhận từ response: ${report.records.confirmedCreatedCustomers}. Chart ID duy nhất xác nhận từ response 2xx: ${report.records.confirmedCreatedCharts}. Request timeout chưa xác nhận được chart: ${report.records.ambiguousTimeoutChartRequests}. Request lỗi khác chưa xác nhận được chart: ${report.records.unconfirmedErrorChartRequests}. Các record test được giữ lại; ID/name/birth inputs nằm trong manifest.private.json (mode 0600), không nằm trong báo cáo public.\n\nSetup customer: ${report.setup?.status ?? 'chưa gửi'}; HTTP ${report.setup?.httpStatus ?? 'chưa nhận'}; ${number(report.setup?.durationMs)} ms, không tính vào burst. Tổng POST đã khởi phát: ${report.posts.total}; customer: ${report.posts.customers}; charts: ${report.posts.charts}.\n\n${report.limitations.map((line) => `- ${line}`).join('\n')}\n`;
}

async function main() {
  const options = argumentsFrom(process.argv.slice(2));
  if (options.help) {
    console.log(
      'Usage: node scripts/chart-performance-remote.mjs --output <fresh-directory> [--env-file <path>]\nReads backend/.env unless --env-file is supplied. Creates one labelled synthetic customer (no email), then exactly one burst of 10 Vedic chart POSTs. Persists test records. No chart smoke, retries, redirects, discovery or cleanup. --help performs no network/config reads.',
    );
    return;
  }
  mkdirSync(path.dirname(options.output), { recursive: true });
  mkdirSync(options.output, { mode: 0o700 });
  const report = {
    startedAt: new Date().toISOString(),
    status: 'preparing',
    scope:
      'Direct REST Core chart compute and save; excludes Lifelight Home, mobile and onboarding',
    target: null,
    timeoutMs: null,
    posts: { customers: 0, charts: 0, total: 0 },
    records: {
      confirmedCreatedCustomers: 0,
      confirmedCreatedCharts: 0,
      confirmedCreatedChartResponses: 0,
      duplicateConfirmedChartIds: 0,
      ambiguousTimeoutChartRequests: 0,
      unconfirmedErrorChartRequests: 0,
    },
    limitations: [
      'Đo REST Core gồm serialize request, fetch, đọc toàn body, parse JSON và validate shape; không bao gồm Lifelight Home/mobile/onboarding. Setup customer và ghi checkpoint riêng không tính vào latency từng chart.',
      'TTFB là thời gian đến khi fetch trả response headers; bodyBytes là số byte body đã giải nén ở client, không phải wire bytes. Mỗi request có deadline phủ cả đọc body; parse/validate đồng bộ được kiểm tra elapsed deadline trước khi công nhận thành công.',
      'Percentile toàn attempt có mẫu bị giới hạn bởi timeout; không thể xem timeout là thời gian server xử lý xong. Percentile thành công chỉ mô tả response thành công.',
      'Tạo chart có lưu DB theo contract hiện tại, kể cả computed cache hit. Chỉ xác nhận record từ response 2xx có ID; timeout/lỗi không chứng minh server chưa tạo record hoặc computation đã dừng.',
      'Không deploy hoặc sửa .env; revision, CPU/replica, queue, cache phía server và thời điểm commit DB không được quan sát độc lập. Birth inputs khác nhau không chứng minh cache hoàn toàn trống.',
      'Cả 10 request dùng chung một synthetic customer; contention theo customer có thể khác 10 customer độc lập. Một burst không đại diện tải duy trì hoặc khả năng auto scale.',
      'Giữ lại customer/chart test được gắn nhãn. Không có chart DELETE qua partner API; không xóa customer để tránh orphan chart. Manifest private phục vụ cleanup sau này; không có cleanup/discovery tự động.',
      'Bắt đầu burst không có warmup/create-chart smoke; DNS/TCP/TLS/connection reuse tùy fetch có thể ảnh hưởng latency. Max in flight phản ánh phía client, không chứng minh mọi request cùng tính toán ở server.',
    ],
  };
  const manifest = {
    startedAt: report.startedAt,
    purpose:
      'Authorized synthetic chart creation performance test; retained for later cleanup',
    customer: {
      request: {
        name: `perf-chart-${report.startedAt.slice(0, 10)}-${randomUUID()}`,
        gender: 'male',
      },
      id: null,
    },
    charts: [],
  };
  const checkpoint = () => {
    const temporary = path.join(options.output, '.manifest.private.json.tmp');
    writeFileSync(temporary, JSON.stringify(manifest, null, 2) + '\n', {
      flag: 'wx',
      mode: 0o600,
    });
    renameSync(temporary, path.join(options.output, 'manifest.private.json'));
  };
  const incrementPost = (kind) => {
    if (
      report.posts.total >= 11 ||
      report.posts[kind] >= (kind === 'customers' ? 1 : 10)
    )
      throw new Error('POST budget exceeded');
    report.posts[kind]++;
    report.posts.total++;
  };
  try {
    checkpoint();
    const config = configuration(options.envFile);
    report.target = config.baseUrl;
    report.timeoutMs = config.timeoutMs;
    report.sourceSha256 = Object.fromEntries(
      [
        ['remote', fileURLToPath(import.meta.url)],
        [
          'client',
          fileURLToPath(
            new URL('./upcoming-performance-client.mjs', import.meta.url),
          ),
        ],
      ].map(([name, filename]) => [
        name,
        createHash('sha256').update(readFileSync(filename)).digest('hex'),
      ]),
    );
    const inputs = birthInputs();
    manifest.charts = inputs.map((input, requestIndex) => ({
      requestIndex,
      input,
      status: 'not-sent',
      id: null,
    }));
    checkpoint();
    incrementPost('customers');
    const setup = await post(
      config,
      '/partner/customers',
      manifest.customer.request,
      hasId,
    );
    report.setup = setup.row;
    manifest.customer.id = setup.id ?? null;
    manifest.customer.outcome = setup.row;
    report.records.confirmedCreatedCustomers = setup.row
      .creationConfirmedFromResponse
      ? 1
      : 0;
    checkpoint();
    if (setup.row.status !== 'success') {
      report.status = 'setup-failed';
      report.chartCallsSkipped = 10;
    } else {
      for (const chart of manifest.charts) {
        chart.input = { customerId: setup.id, ...chart.input };
        chart.status = 'dispatch-planned';
      }
      manifest.dispatchNote =
        'Requests may have been sent after this checkpoint; a missing outcome is not permission to retry.';
      checkpoint();
      const started = performance.now();
      let inFlight = 0;
      let maxInFlight = 0;
      const completed = await Promise.allSettled(
        manifest.charts.map(async (chart) => {
          const dispatched = performance.now();
          maxInFlight = Math.max(maxInFlight, ++inFlight);
          incrementPost('charts');
          const result = await post(
            config,
            '/partner/charts',
            chart.input,
            validChart,
          );
          inFlight--;
          const row = {
            requestIndex: chart.requestIndex,
            scheduledAtMs: 0,
            dispatchedAtMs: dispatched - started,
            dispatchDelayMs: dispatched - started,
            ...result.row,
          };
          chart.id = result.id ?? null;
          chart.status = row.status;
          chart.outcome = row;
          checkpoint();
          return row;
        }),
      );
      const rows = manifest.charts.flatMap((chart) =>
        chart.outcome ? [chart.outcome] : [],
      );
      report.scenario = scenarioSummary(
        rows,
        performance.now() - started,
        maxInFlight,
      );
      if (completed.some((result) => result.status === 'rejected')) {
        report.status = 'failed';
        report.failure =
          'A local evidence operation failed; all chart calls were awaited';
      } else {
        report.status =
          report.scenario.successCount === 10
            ? 'complete'
            : 'complete-with-errors';
      }
    }
  } catch {
    report.status = 'failed';
    report.failure =
      'Configuration, setup or local evidence operation failed; raw error omitted';
  } finally {
    const confirmed = manifest.charts.filter(
      (chart) => chart.outcome?.creationConfirmedFromResponse && chart.id,
    );
    report.records.confirmedCreatedChartResponses = confirmed.length;
    report.records.confirmedCreatedCharts = new Set(
      confirmed.map((chart) => chart.id),
    ).size;
    report.records.duplicateConfirmedChartIds =
      confirmed.length - report.records.confirmedCreatedCharts;
    report.records.ambiguousTimeoutChartRequests = manifest.charts.filter(
      (chart) =>
        chart.status === 'timeout' &&
        !chart.outcome?.creationConfirmedFromResponse,
    ).length;
    report.records.unconfirmedErrorChartRequests = manifest.charts.filter(
      (chart) =>
        chart.status === 'error' &&
        !chart.outcome?.creationConfirmedFromResponse,
    ).length;
    report.finishedAt = new Date().toISOString();
    manifest.finishedAt = report.finishedAt;
    checkpoint();
    writeFileSync(
      path.join(options.output, 'results.json'),
      JSON.stringify(report, null, 2) + '\n',
      {
        flag: 'wx',
        mode: 0o600,
      },
    );
    writeFileSync(path.join(options.output, 'report.md'), markdown(report), {
      flag: 'wx',
      mode: 0o600,
    });
  }
  console.log(
    JSON.stringify({
      status: report.status,
      chartPosts: report.posts.charts,
      successfulResponses: report.scenario?.successCount ?? 0,
      timeouts: report.scenario?.timeoutCount ?? 0,
      confirmedCreatedCharts: report.records.confirmedCreatedCharts,
      output: options.output,
    }),
  );
  if (report.status !== 'complete') process.exitCode = 1;
}

await main().catch(() => {
  console.error(
    'Chart benchmark did not complete; raw error omitted. Use --help and a fresh output directory. Check saved evidence before considering any new run.',
  );
  process.exitCode = 1;
});
