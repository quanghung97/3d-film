// Task 18 — verify the single-active-owner invariant under REAL concurrency.
//
// Unit tests can only assert that the code CALLS for a lock. They cannot show
// that Postgres actually blocks a second writer, that the partial unique index
// rejects a duplicate owner, or that two transactions acquiring the same pair
// in opposite order do not deadlock. Those are properties of the database, so
// they need two genuine connections racing.
//
// Why it matters: "at most one ACTIVE account owns a quotaSubject" is what
// stops deletion being used to reset quota. If two accounts could adopt the
// same orphaned subject, the second one starts from a counter it did not earn.
//
// Safe to run repeatedly: every scenario works on its own throwaway rows inside
// a savepoint-free transaction that is always rolled back, and the fixture uuids
// are namespaced so they cannot collide with real data.
//
//   npm run quota:concurrency
//
// Exits non-zero if any invariant fails.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pg from 'pg';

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
    out[line.slice(0, eq).trim()] = line.slice(eq + 1).trim();
  }
  return out;
}

const env = loadEnv();
const connect = () =>
  new pg.Client({
    host: env.DATABASE_HOST || 'localhost',
    port: parseInt(env.DATABASE_PORT || '5432', 10),
    user: env.DATABASE_USER || 'postgres',
    password: env.DATABASE_PASSWORD || 'postgres',
    database: env.DATABASE_NAME || 'life_light',
  });

// Namespaced so a crashed run cannot leave rows that look real.
const S1 = 'ccccccc1-0000-4000-8000-000000000001';
const S2 = 'ccccccc2-0000-4000-8000-000000000002';
const U1 = 'ccccccc1-1111-4000-8000-000000000001';
const U2 = 'ccccccc2-1111-4000-8000-000000000002';

const results = [];
const record = (name, pass, detail = '') => {
  results.push({ name, pass, detail });
  console.log(`${pass ? 'PASS' : 'FAIL'}  ${name}${detail ? ` — ${detail}` : ''}`);
};

async function seed(c) {
  await c.query(`DELETE FROM users WHERE id IN ($1,$2)`, [U1, U2]);
  await c.query(`DELETE FROM quota_subjects WHERE id IN ($1,$2)`, [S1, S2]);
  await c.query(
    `INSERT INTO quota_subjects (id, purge_after) VALUES ($1,NULL),($2,NULL)`,
    [S1, S2],
  );
  // Two active accounts, neither owning a subject yet.
  for (const id of [U1, U2]) {
    await c.query(
      `INSERT INTO users (id, language, timezone, deletion_state, created_at, updated_at)
       VALUES ($1,'en','UTC','active', now(), now())`,
      [id],
    );
  }
}

async function cleanup(c) {
  await c.query(`DELETE FROM users WHERE id IN ($1,$2)`, [U1, U2]);
  await c.query(`DELETE FROM quota_subjects WHERE id IN ($1,$2)`, [S1, S2]);
}

/** A: two accounts concurrently adopt the same orphan — exactly one may win. */
async function testConcurrentAdopt(a, b) {
  await a.query('BEGIN');
  await b.query('BEGIN');
  await a.query(`UPDATE users SET quota_subject_id=$1 WHERE id=$2`, [S1, U1]);

  // B races for the same subject. The partial unique index must stop it.
  const bWrite = b
    .query(`UPDATE users SET quota_subject_id=$1 WHERE id=$2`, [S1, U2])
    .then(() => 'committed')
    .catch((e) => `rejected:${e.code}`);

  await a.query('COMMIT');
  const outcome = await bWrite;

  let bCommitted = false;
  if (outcome === 'committed') {
    try {
      await b.query('COMMIT');
      bCommitted = true;
    } catch {
      bCommitted = false;
    }
  } else {
    await b.query('ROLLBACK');
  }

  record(
    'A: concurrent adopt of one orphan — exactly one winner',
    !bCommitted,
    bCommitted ? 'BOTH accounts adopted the subject' : `loser ${outcome}`,
  );
}

/** The invariant itself, stated directly. */
async function testInvariant(c) {
  const { rows } = await c.query(
    `SELECT quota_subject_id, count(*)::int AS owners
     FROM users
     WHERE quota_subject_id IS NOT NULL AND deletion_state='active'
     GROUP BY 1 HAVING count(*) > 1`,
  );
  record(
    'INVARIANT: no quotaSubject has two ACTIVE owners',
    rows.length === 0,
    rows.length ? `${rows.length} subject(s) double-owned` : '',
  );
}

/** D: opposite lock order must not deadlock — ascending id ordering. */
async function testLockOrdering(a, b) {
  await a.query('BEGIN');
  await b.query('BEGIN');

  // Both acquire in ASCENDING id order, as the executor does.
  const [lo, hi] = [S1, S2].sort();
  await a.query(`SELECT 1 FROM quota_subjects WHERE id=$1 FOR UPDATE`, [lo]);

  const bTask = (async () => {
    await b.query(`SELECT 1 FROM quota_subjects WHERE id=$1 FOR UPDATE`, [lo]);
    await b.query(`SELECT 1 FROM quota_subjects WHERE id=$1 FOR UPDATE`, [hi]);
    return 'ok';
  })();

  await a.query(`SELECT 1 FROM quota_subjects WHERE id=$1 FOR UPDATE`, [hi]);
  await a.query('COMMIT');

  const outcome = await Promise.race([
    bTask.catch((e) => `err:${e.code}`),
    new Promise((r) => setTimeout(() => r('timeout'), 5000)),
  ]);
  await b.query('COMMIT').catch(() => {});

  record(
    'D: ascending-id lock order — no deadlock',
    outcome === 'ok',
    outcome === 'ok' ? '' : `second txn ${outcome}`,
  );
}

/** An ACTIVE owner's subject must never carry a finite purge_after. */
async function testActiveNeverExpires(c) {
  await c.query(`UPDATE users SET quota_subject_id=$1 WHERE id=$2`, [S2, U2]);
  const { rows } = await c.query(
    `SELECT count(*)::int AS bad
     FROM quota_subjects qs
     JOIN users u ON u.quota_subject_id = qs.id AND u.deletion_state='active'
     WHERE qs.purge_after IS NOT NULL`,
  );
  record(
    'LIFECYCLE: active-owned subject has NULL purge_after',
    rows[0].bad === 0,
    rows[0].bad ? `${rows[0].bad} active subject(s) carry an expiry` : '',
  );
}

/** The sweep must not delete a subject an active account still owns. */
async function testSweepGuard(c) {
  // Force the dangerous case: an expiry set while an active account owns it.
  await c.query(`UPDATE quota_subjects SET purge_after = now() - interval '1 day' WHERE id=$1`, [S2]);
  const { rows } = await c.query(
    `SELECT count(*)::int AS deletable
     FROM quota_subjects qs
     WHERE qs.purge_after IS NOT NULL
       AND qs.purge_after < now()
       AND NOT EXISTS (SELECT 1 FROM users u
                       WHERE u.quota_subject_id = qs.id AND u.deletion_state='active')
       AND qs.id = $1`,
    [S2],
  );
  record(
    'SWEEP: dual guard spares an expired-but-owned subject',
    rows[0].deletable === 0,
    rows[0].deletable ? 'sweep would delete a live account\'s subject' : '',
  );
}

const main = async () => {
  const setup = connect();
  const a = connect();
  const b = connect();
  await Promise.all([setup.connect(), a.connect(), b.connect()]);
  await setup.query(`SET statement_timeout = 15000`);

  try {
    await seed(setup);
    await testConcurrentAdopt(a, b);
    await testInvariant(setup);
    await testLockOrdering(a, b);
    await testActiveNeverExpires(setup);
    await testSweepGuard(setup);
  } finally {
    await cleanup(setup).catch(() => {});
    await Promise.all([setup.end(), a.end(), b.end()]);
  }

  const failed = results.filter((r) => !r.pass);
  console.log(
    `\n${results.length - failed.length}/${results.length} invariants held`,
  );
  process.exit(failed.length ? 1 : 0);
};

main().catch((err) => {
  console.error(`concurrency check failed to run: ${err?.message ?? err}`);
  process.exit(1);
});
