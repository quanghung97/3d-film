// @ts-nocheck
import * as fs from 'node:fs';
import * as path from 'node:path';

/**
 * Single source of truth for the rectification wire contract that mobile's
 * data-layer tests parse/build against. Every value captured here comes
 * from `rectification.e2e-spec.ts` driving a mocked gRPC stream through the
 * REAL controller/service and reading the genuine serialized SSE bytes
 * (`res.text`) or the real HTTP request body that got a 200 — nobody
 * hand-types these shapes.
 *
 * Default run (`npm run test:e2e -- rectification`): compares `actual`
 * against the committed `contracts/rectification/wire-golden.json` and
 * FAILS on any drift (renamed key, re-nested payload, changed value).
 * Regenerate deliberately after a real, reviewed contract change:
 *   UPDATE_GOLDEN=1 npm run test:e2e -- rectification
 */
const GOLDEN_PATH = path.join(
  __dirname,
  '../../../../contracts/rectification/wire-golden.json',
);

function readGolden(): Record<string, unknown> {
  if (!fs.existsSync(GOLDEN_PATH)) return {};
  return JSON.parse(fs.readFileSync(GOLDEN_PATH, 'utf8'));
}

function writeGolden(golden: Record<string, unknown>): void {
  fs.mkdirSync(path.dirname(GOLDEN_PATH), { recursive: true });
  fs.writeFileSync(GOLDEN_PATH, `${JSON.stringify(golden, null, 2)}\n`);
}

export function assertWireGolden(key: string, actual: unknown): void {
  const golden = readGolden();

  if (process.env.UPDATE_GOLDEN === '1') {
    golden[key] = actual;
    writeGolden(golden);
    return;
  }

  if (!(key in golden)) {
    throw new Error(
      `Missing golden fixture "${key}" in ${GOLDEN_PATH}. Regenerate with ` +
        `UPDATE_GOLDEN=1 npm run test:e2e -- rectification after reviewing ` +
        `the contract change.`,
    );
  }

  expect(actual).toEqual(golden[key]);
}

/** Extracts each `data: {...}` SSE frame from raw `res.text`, in order. */
export function parseSseFrames(text: string): Record<string, unknown>[] {
  return text
    .split('\n\n')
    .map((chunk) => chunk.trim())
    .filter((chunk) => chunk.startsWith('data:'))
    .map((chunk) => JSON.parse(chunk.slice('data:'.length).trim()));
}

/**
 * Replaces every occurrence of a server-generated random id (e.g.
 * `proposedTimeId`, `RectificationSession.id`) with a fixed placeholder so
 * the golden fixture is stable across runs while every OTHER key/value in
 * the real response stays byte-identical to what the backend emitted.
 */
export function normalizeIds<T>(value: T, ...ids: string[]): T {
  let json = JSON.stringify(value);
  for (const id of ids) {
    if (!id) continue;
    json = json.split(id).join('<id>');
  }
  return JSON.parse(json);
}
