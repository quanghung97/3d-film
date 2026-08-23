// Real integration smoke test for the Vedic partner client against the
// core-vedic DEV backend (no mocks). Exercises:
//   - REST: findOrCreateCustomer, createChart, createCompatibility,
//           getPanchangaEvents, getPanchangaAspects
//   - gRPC (public-vedic-sdk JyotishClient): deepDive, compatibilityNarrative
//
// Config is read from backend/.env (the real dev endpoints + PARTNER_API_KEY).
// A hard timeout bounds the whole run so a TLS/gRPC mismatch can't hang it.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { JyotishClient } from 'public-vedic-sdk';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const envPath = path.resolve(__dirname, '..', '.env');

function loadEnv() {
  const out = {};
  if (!fs.existsSync(envPath)) return out;
  for (const raw of fs.readFileSync(envPath, 'utf8').split('\n')) {
    const line = raw.trim();
    if (!line || line.startsWith('#')) continue;
    const eq = line.indexOf('=');
    if (eq === -1) continue;
    const key = line.slice(0, eq).trim();
    let val = line.slice(eq + 1).trim();
    if (
      (val.startsWith('"') && val.endsWith('"')) ||
      (val.startsWith("'") && val.endsWith("'"))
    ) {
      val = val.slice(1, -1);
    }
    out[key] = val;
  }
  return out;
}

const env = loadEnv();
const PARTNER_API_KEY = env.PARTNER_API_KEY || '';
const REST_BASE = env.REST_TARGET_BASE_URL || '';
const GRPC_HOST = env.GRPC_TARGET_HOST || '';
const GRPC_PORT = parseInt(env.GRPC_TARGET_PORT || '443', 10);
const GRPC_USE_TLS = (env.GRPC_USE_TLS || 'true') !== 'false';

if (!PARTNER_API_KEY || !REST_BASE || !GRPC_HOST) {
  console.error(
    'Missing required env: PARTNER_API_KEY / REST_TARGET_BASE_URL / GRPC_TARGET_HOST',
  );
  process.exit(1);
}

const HARD_TIMEOUT_MS = 120_000;
const fetchTimeout = (ms) => ({ signal: AbortSignal.timeout(ms) });

const log = (...a) => console.log(...a);
const ok = (m) => `  PASS  ${m}`;
const fail = (m) => `  FAIL  ${m}`;
const results = [];
function record(name, passed, detail) {
  results.push({ name, passed, detail });
  log(passed ? ok(name) : fail(name));
  if (detail) log(`        ${detail}`);
}

// ---- REST helpers (identical shape to VedicRestClient) ----
async function restPost(path, body) {
  const res = await fetch(`${REST_BASE}${path}`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${PARTNER_API_KEY}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(body),
    ...fetchTimeout(30_000),
  });
  const text = await res.text();
  let json;
  try {
    json = text ? JSON.parse(text) : {};
  } catch {
    json = { _raw: text };
  }
  if (!res.ok) {
    const err = new Error(
      `REST ${res.status} ${path} :: ${json.error || text.slice(0, 200)}` +
        (json.details ? ` :: details=${JSON.stringify(json.details).slice(0, 300)}` : ''),
    );
    err.status = res.status;
    err.code = json.code;
    throw err;
  }
  return json;
}

async function restGet(path, query) {
  const params = new URLSearchParams();
  for (const [k, v] of Object.entries(query)) {
    if (v !== undefined && v !== '') params.set(k, String(v));
  }
  const res = await fetch(`${REST_BASE}${path}?${params.toString()}`, {
    headers: { Authorization: `Bearer ${PARTNER_API_KEY}` },
    ...fetchTimeout(30_000),
  });
  const text = await res.text();
  let json;
  try {
    json = text ? JSON.parse(text) : {};
  } catch {
    json = { _raw: text };
  }
  if (!res.ok) {
    const err = new Error(
      `REST ${res.status} ${path} :: ${json.error || text.slice(0, 200)}` +
        (json.details ? ` :: details=${JSON.stringify(json.details).slice(0, 300)}` : ''),
    );
    err.status = res.status;
    err.code = json.code;
    throw err;
  }
  return json;
}

// ---- gRPC helper (real JyotishClient) ----
function withTimeout(promise, ms, label) {
  return Promise.race([
    promise,
    new Promise((_, rej) =>
      setTimeout(() => rej(new Error(`${label} timed out after ${ms}ms`)), ms),
    ),
  ]);
}

function collectStream(stream, label) {
  return withTimeout(
    (async () => {
      let text = '';
      let errored = null;
      for await (const ev of stream) {
        if (ev.kind === 'text_delta') text += ev.event.content;
        else if (ev.kind === 'error')
          errored = ev.event.code || ev.event.message;
      }
      return { text, errored };
    })(),
    60_000,
    label,
  );
}

// ---- main ----
const TEST_SUBJECT = {
  name: `smoke-${Date.now()}`,
  date: '1990-05-15',
  time: '10:30:00',
  place: 'Hanoi, Vietnam',
  latitude: 21.0278,
  longitude: 105.8342,
  timezone: 'Asia/Ho_Chi_Minh',
  gender: 'male',
};

async function main() {
  log('\n=== Vedic partner client — REAL dev integration smoke ===');
  log(`REST_BASE      : ${REST_BASE}`);
  log(`GRPC_TARGET    : ${GRPC_HOST}:${GRPC_PORT} (tls=${GRPC_USE_TLS})`);
  log(`PARTNER_API_KEY: ${PARTNER_API_KEY ? '<present>' : '<MISSING>'}\n`);

  // 1) findOrCreateCustomer
  let customerId;
  try {
    const r = await restPost('/partner/customers', {
      name: TEST_SUBJECT.name,
      gender: TEST_SUBJECT.gender,
    });
    customerId = r.id;
    record('REST findOrCreateCustomer', !!customerId, `customerId=${customerId}`);
  } catch (e) {
    record('REST findOrCreateCustomer', false, e.message);
    customerId = null;
  }

  // 2) createChart
  let chartId;
  if (customerId) {
    try {
      const r = await restPost('/partner/charts', {
        customerId,
        date: TEST_SUBJECT.date,
        time: TEST_SUBJECT.time,
        place: TEST_SUBJECT.place,
        latitude: TEST_SUBJECT.latitude,
        longitude: TEST_SUBJECT.longitude,
        timezone: TEST_SUBJECT.timezone,
        gender: TEST_SUBJECT.gender,
      });
      chartId = r.id;
      record('REST createChart', !!chartId, `chartId=${chartId}`);
    } catch (e) {
      record('REST createChart', false, e.message);
    }
  }

  // 3) gRPC deepDive (needs persisted chart for customerId)
  const grpcClient = new JyotishClient(PARTNER_API_KEY, {
    host: GRPC_HOST,
    port: GRPC_PORT,
    useTls: GRPC_USE_TLS,
  });
  if (customerId) {
    try {
      const out = await collectStream(
        grpcClient.deepDive({
          customerId,
          topic: 'health',
          personaId: 'digital-soulmate',
          language: 'en',
          currentTimezone: TEST_SUBJECT.timezone,
        }),
        'deepDive',
      );
      if (out.errored) {
        record('gRPC deepDive', false, `stream error: ${out.errored}`);
      } else {
        record(
          'gRPC deepDive',
          out.text.length > 0,
          `chars=${out.text.length} :: ${out.text.slice(0, 80).replace(/\n/g, ' ')}…`,
        );
      }
    } catch (e) {
      record('gRPC deepDive', false, e.message);
    }
  }

  // 4) createCompatibility (partnerA persisted chart, partnerB inline birth data)
  let compatibilityId;
  if (customerId && chartId) {
    try {
      const r = await restPost('/partner/compatibility', {
        customerId,
        partnerA: { chartId },
        partnerB: {
          date: '1992-09-21',
          time: '14:15:00',
          place: 'Ho Chi Minh City, Vietnam',
          latitude: 10.8231,
          longitude: 106.6297,
          timezone: 'Asia/Ho_Chi_Minh',
          gender: 'female',
        },
        mode: 'vedic',
      });
      compatibilityId = r.compatibilityId || (r.id ?? r.result?.id);
      record(
        'REST createCompatibility',
        !!compatibilityId,
        `compatibilityId=${compatibilityId}`,
      );
    } catch (e) {
      record('REST createCompatibility', false, e.message);
    }
  }

  // 5) gRPC compatibilityNarrative
  if (compatibilityId) {
    try {
      const out = await collectStream(
        grpcClient.compatibilityNarrative({
          compatibilityId,
          language: 'en',
        }),
        'compatibilityNarrative',
      );
      if (out.errored) {
        record(
          'gRPC compatibilityNarrative',
          false,
          `stream error: ${out.errored}`,
        );
      } else {
        record(
          'gRPC compatibilityNarrative',
          out.text.length > 0,
          `chars=${out.text.length} :: ${out.text.slice(0, 80).replace(/\n/g, ' ')}…`,
        );
      }
    } catch (e) {
      record('gRPC compatibilityNarrative', false, e.message);
    }
  }

  // 6) panchanga events
  const today = new Date();
  const fmt = (d) => d.toISOString().slice(0, 10);
  const from = fmt(today);
  const to = fmt(new Date(today.getTime() + 7 * 86400_000));
  try {
    const r = await restGet('/partner/panchanga/events', {
      from,
      to,
      timezone: TEST_SUBJECT.timezone,
      limit: 10,
    });
    const arr = Array.isArray(r.data) ? r.data : [];
    record(
      'REST getPanchangaEvents',
      true,
      `count=${arr.length} (raw keys: ${Object.keys(r).join(',')})`,
    );
    log(
      '        RAW panchanga/events (first 600): ' +
        JSON.stringify(r).slice(0, 600),
    );
  } catch (e) {
    record('REST getPanchangaEvents', false, e.message);
  }

  // 7) panchanga aspects (wider window — aspect cycles are long)
  try {
    const aw = new Date(today.getTime() + 60 * 86400_000)
      .toISOString()
      .slice(0, 10);
    const r = await restGet('/partner/panchanga/aspects', {
      from,
      to: aw,
      timezone: TEST_SUBJECT.timezone,
      limit: 10,
    });
    const arr = Array.isArray(r.transitAspects) ? r.transitAspects : [];
    record(
      'REST getPanchangaAspects',
      true,
      `count=${arr.length} (raw keys: ${Object.keys(r).join(',')})`,
    );
    log('        RAW panchanga/aspects: ' + JSON.stringify(r).slice(0, 800));
  } catch (e) {
    record('REST getPanchangaAspects', false, e.message);
  }

  log('\n=== Summary ===');
  const passed = results.filter((r) => r.passed).length;
  for (const r of results) {
    log(`  [${r.passed ? 'PASS' : 'FAIL'}] ${r.name}`);
  }
  log(`\n  ${passed}/${results.length} checks passed`);
  process.exit(passed === results.length ? 0 : 3);
}

const killer = setTimeout(() => {
  console.error('\nHARD TIMEOUT — aborting run (likely gRPC TLS/hang)');
  process.exit(2);
}, HARD_TIMEOUT_MS);
killer.unref?.();

main().catch((e) => {
  console.error('FATAL', e);
  process.exit(1);
});
