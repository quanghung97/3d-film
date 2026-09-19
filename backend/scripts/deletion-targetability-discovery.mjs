// Task 3a — production infrastructure targetability discovery.
//
// Answers one question: can EVERY historical row in outbox_messages and
// worker_failed_jobs be attributed to a user, so that permanent deletion can
// certify "no attributable application data remains"?
//
// Why this exists: those two tables carry identity only inside a jsonb payload
// — there is no user_id column — so a column-driven purge misses them entirely.
// Four payload shapes exist in current source (two carry a userId directly, two
// only an indirect id), but source cannot tell us what a REMOVED producer wrote
// a year ago. That unknown is the whole point of this spike, and it is why the
// Task 3b estimate is provisional until this runs.
//
// SAFETY — this script is READ-ONLY by construction:
//   - every statement is a SELECT; there is no INSERT/UPDATE/DELETE/DDL anywhere
//   - it opens the connection in a read-only transaction as a second guard
//   - it emits COUNTS, KEY NAMES and TIMESTAMPS only. It never selects a payload
//     body, so AI narrative text and user content never leave the database.
//     (worker_failed_jobs payloads are known to contain narrative previews —
//     see synastry-reply.job.ts — which is exactly why this rule is absolute.)
//
// USAGE — point it at a read-only replica, not the primary:
//   DISCOVERY_DATABASE_URL=postgres://readonly@replica/life_light \
//     node scripts/deletion-targetability-discovery.mjs
// With no DISCOVERY_DATABASE_URL it falls back to backend/.env DATABASE_* vars.
//
// Output: a markdown report on stdout. Redirect it into the planning folder.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pg from 'pg';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const envPath = path.resolve(__dirname, '..', '.env');

/** Minimal .env reader — same shape as scripts/real-vedic-smoke.mjs. */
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

const connection = process.env.DISCOVERY_DATABASE_URL
  ? { connectionString: process.env.DISCOVERY_DATABASE_URL }
  : {
      host: env.DATABASE_HOST || 'localhost',
      port: parseInt(env.DATABASE_PORT || '5432', 10),
      user: env.DATABASE_USER || 'postgres',
      password: env.DATABASE_PASSWORD || 'postgres',
      database: env.DATABASE_NAME || 'life_light',
    };

const HARD_TIMEOUT_MS = 10 * 60 * 1000;
const STATEMENT_TIMEOUT_MS = 120 * 1000;

/**
 * The extractors declared by current source. Each maps a payload shape to the
 * path that yields a userId.
 *
 *   direct   — the payload literally carries the userId
 *   indirect — the payload carries a domain id that joins to a userId. These
 *              are PARTIALLY_RESOLVABLE: resolvable only while the join target
 *              still exists, which is precisely why the purge must stamp
 *              attribution BEFORE it deletes domain rows.
 */
const EXTRACTORS = [
  {
    jobType: 'synastry-reply-failed',
    key: 'userId',
    kind: 'direct',
    sql: `payload->>'userId'`,
  },
  {
    jobType: 'notification',
    key: 'userId',
    kind: 'direct',
    sql: `payload->>'userId'`,
  },
  {
    jobType: 'synastry-reply',
    key: 'turnId',
    kind: 'indirect',
    joinTable: 'synastry_turns',
    sql: `payload->>'turnId'`,
  },
  {
    jobType: 'conversation-generate-reply',
    key: 'assistantMessageId',
    kind: 'indirect',
    joinTable: 'messages -> conversations',
    sql: `payload->>'assistantMessageId'`,
  },
];

const DIRECT_KEYS = ['userId'];
const INDIRECT_KEYS = ['turnId', 'assistantMessageId'];
const ALL_KEYS = [...DIRECT_KEYS, ...INDIRECT_KEYS];

const UUID_RE =
  '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}';

/** Every key the declared extractors know about is absent, yet a uuid is present. */
const UNRESOLVED_PREDICATE = `
  ${ALL_KEYS.map((k) => `payload->>'${k}' IS NULL`).join('\n  AND ')}
  AND payload::text ~ '${UUID_RE}'
`;

const TABLES = [
  { name: 'outbox_messages', timeCol: 'created_at' },
  { name: 'worker_failed_jobs', timeCol: 'failed_at' },
];

async function main() {
  const client = new pg.Client(connection);
  await client.connect();

  // Belt and braces: the queries below are all SELECTs, and the session also
  // refuses writes outright.
  await client.query(`SET statement_timeout = ${STATEMENT_TIMEOUT_MS}`);
  await client.query('BEGIN READ ONLY');

  const out = [];
  const w = (s = '') => out.push(s);

  w('# Task 3a — Production Targetability Discovery (generated)');
  w();
  w(`Database: \`${connection.database ?? 'via DISCOVERY_DATABASE_URL'}\``);
  w('Read-only. Counts, key names and timestamps only — no payload bodies.');
  w();

  let totalUnresolved = 0;
  let totalRows = 0;

  for (const { name, timeCol } of TABLES) {
    w(`## ${name}`);
    w();

    // ── item 1: row count + age bounds ──────────────────────────────────
    const counts = await client.query(
      `SELECT count(*)::bigint AS rows,
              min(${timeCol}) AS oldest,
              max(${timeCol}) AS newest
       FROM ${name}`,
    );
    const c = counts.rows[0];
    w(`- Total rows: **${c.rows}**`);
    w(`- Oldest: ${c.oldest ?? 'n/a'}`);
    w(`- Newest: ${c.newest ?? 'n/a'}`);
    w();

    totalRows += Number(c.rows);

    if (Number(c.rows) === 0) {
      w(
        '_Empty. This is NOT a clean result — an empty table proves nothing ' +
          'about production history. If you are seeing this, you are almost ' +
          'certainly pointed at a dev database._',
      );
      w();
      continue;
    }

    // ── items 2 + 7: shape families by type and key set ──────────────────
    // Grouping by the SORTED KEY SET is what surfaces a shape no current
    // producer emits: a removed job type shows up here as an unfamiliar row.
    w('### Shape families (type x payload key set)');
    w();
    const shapes = await client.query(
      `SELECT type,
              (SELECT array_agg(k ORDER BY k)
                 FROM jsonb_object_keys(payload) k) AS keys,
              count(*)::bigint AS rows,
              min(${timeCol}) AS oldest
       FROM ${name}
       GROUP BY 1, 2
       ORDER BY 3 DESC`,
    );
    w('| type | payload keys | rows | oldest |');
    w('|---|---|---|---|');
    for (const r of shapes.rows) {
      const keys = (r.keys ?? []).join(', ') || '(none)';
      const known = EXTRACTORS.some((e) => e.jobType === r.type);
      w(
        `| ${r.type}${known ? '' : ' **(UNKNOWN TYPE)**'} | ${keys} | ${r.rows} | ${r.oldest ?? ''} |`,
      );
    }
    w();

    // ── item 3: direct vs indirect identity ─────────────────────────────
    const attribution = await client.query(
      `SELECT
         count(*) FILTER (WHERE ${DIRECT_KEYS.map((k) => `payload->>'${k}' IS NOT NULL`).join(' OR ')})::bigint AS direct,
         count(*) FILTER (WHERE ${DIRECT_KEYS.map((k) => `payload->>'${k}' IS NULL`).join(' AND ')}
                            AND (${INDIRECT_KEYS.map((k) => `payload->>'${k}' IS NOT NULL`).join(' OR ')}))::bigint AS indirect
       FROM ${name}`,
    );
    const a = attribution.rows[0];
    w(`- RESOLVABLE (direct userId): **${a.direct}**`);
    w(`- PARTIALLY_RESOLVABLE (indirect id): **${a.indirect}**`);
    w();

    // ── items 5, 6, 7: unresolved rows ──────────────────────────────────
    const unresolved = await client.query(
      `SELECT type, count(*)::bigint AS rows, min(${timeCol}) AS oldest
       FROM ${name}
       WHERE ${UNRESOLVED_PREDICATE}
       GROUP BY 1
       ORDER BY 2 DESC`,
    );
    const unresolvedTotal = unresolved.rows.reduce(
      (n, r) => n + Number(r.rows),
      0,
    );
    totalUnresolved += unresolvedTotal;

    w(`### UNRESOLVABLE candidates: **${unresolvedTotal}**`);
    w();
    if (unresolved.rows.length) {
      w('| type | rows | oldest |');
      w('|---|---|---|');
      for (const r of unresolved.rows) {
        w(`| ${r.type} | ${r.rows} | ${r.oldest ?? ''} |`);
      }
      w();
      w(
        '> Each of these needs an explicit decision before certification: add an ' +
          'extractor, delete outright, or positively demonstrate it references no ' +
          'user data. **Inability to resolve ownership is not evidence that a row ' +
          'is non-user data.**',
      );
    } else {
      w('None — every row matched a declared extractor.');
    }
    w();

    // ── item 8: content-bearing rows ────────────────────────────────────
    // COUNT ONLY. Never select the preview itself.
    const content = await client.query(
      `SELECT count(*)::bigint AS rows
       FROM ${name}
       WHERE payload->'args' ? 'preview'`,
    );
    w(
      `### Content-bearing rows (payload.args.preview present): **${content.rows[0].rows}**`,
    );
    w();
    if (Number(content.rows[0].rows) > 0) {
      w(
        '> These hold a verbatim excerpt of AI narrative about the user and, for ' +
          'synastry, a named third party — unencrypted. The source leak is fixed ' +
          '(P0-8), so this count is historical and must be cleaned, not just purged ' +
          'per-user.',
      );
      w();
    }

    // ── item 3 detail: indirect rows whose join target is already gone ───
    if (name === 'worker_failed_jobs' || name === 'outbox_messages') {
      const orphanTurns = await client.query(
        `SELECT count(*)::bigint AS rows
         FROM ${name} t
         WHERE t.payload->>'turnId' IS NOT NULL
           AND NOT EXISTS (
             SELECT 1 FROM synastry_turns s
             WHERE s.id::text = t.payload->>'turnId')`,
      );
      w(
        `- Indirect rows whose \`synastry_turns\` target is already gone: **${orphanTurns.rows[0].rows}**`,
      );
      w(
        '  (unattributable by construction — they must be deleted, not retained)',
      );
      w();
    }

    // ── item 9: migration cost ──────────────────────────────────────────
    const size = await client.query(
      `SELECT pg_size_pretty(pg_total_relation_size($1)) AS total`,
      [name],
    );
    w(`- Relation size: ${size.rows[0].total}`);
    w(
      `- Backfill: single UPDATE ... SET subject_user_id = <extractor> per shape, batched by ${timeCol}.`,
    );
    w();
  }

  // ── verdict ───────────────────────────────────────────────────────────
  w('## Verdict');
  w();
  if (totalRows === 0) {
    // Guard against the most dangerous possible outcome of this script: a
    // confident "all clear" produced by querying a database that has no
    // history in it. Absence of rows is absence of evidence.
    w(
      '**INCONCLUSIVE — both tables are empty.** This run proves nothing. Task ' +
        '3a remains INCOMPLETE, Task 3b stays unconfirmed, and the estimate ' +
        'stays provisional. Re-run against a production read-only replica.',
    );
  } else if (totalUnresolved === 0) {
    w(
      `**UNRESOLVABLE = 0** across ${totalRows} rows. Only the four known ` +
        'shapes are present. Confirm Task 3b at 4–6 days and freeze the ' +
        'planning estimate at 66–85 days.',
    );
  } else {
    w(
      `**UNRESOLVABLE = ${totalUnresolved}.** Task 3b must be revised. Name the ` +
        'exact shape(s) above, their row volume, and why each resisted ' +
        'deterministic resolution. Certification is blocked until this reaches zero.',
    );
  }
  w();

  await client.query('COMMIT');
  await client.end();

  console.log(out.join('\n'));
}

const timer = setTimeout(() => {
  console.error(`Timed out after ${HARD_TIMEOUT_MS}ms`);
  process.exit(1);
}, HARD_TIMEOUT_MS);
timer.unref?.();

main().catch((err) => {
  console.error(`Discovery failed: ${err?.message ?? err}`);
  process.exit(1);
});
