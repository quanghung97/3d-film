// @ts-nocheck
import * as fs from 'node:fs';
import * as path from 'node:path';

/**
 * Feature-parameterized wire-contract golden, for contracts consumed by the
 * mobile data layer. Values must come from an e2e spec driving the REAL
 * controller/service and reading the genuine serialized response body — never
 * hand-typed, and never copied from the DTO source (a name copied from the DTO
 * proves only that you can read the DTO, not that the wire carries it).
 *
 * The repository does not generate a client from OpenAPI: `journal_api.dart`
 * and friends are written by hand. This file is therefore the only thing
 * standing between a backend rename and a mobile parser that silently reads
 * `undefined` at runtime.
 *
 * Default run (`npm run test:e2e -- <feature>`): compares against the committed
 * `contracts/<feature>/wire-golden.json` and FAILS on any drift. Regenerate
 * deliberately after a reviewed contract change:
 *   UPDATE_GOLDEN=1 npm run test:e2e -- <feature>
 *
 * `test/modules/rectification/wire-golden.util.ts` predates this and stays as
 * it is; it can migrate here in its own change.
 */
function goldenPath(feature: string): string {
  return path.join(
    __dirname,
    '../../../contracts',
    feature,
    'wire-golden.json',
  );
}

function readGolden(feature: string): Record<string, unknown> {
  const p = goldenPath(feature);
  if (!fs.existsSync(p)) return {};
  return JSON.parse(fs.readFileSync(p, 'utf8'));
}

function writeGolden(feature: string, golden: Record<string, unknown>): void {
  const p = goldenPath(feature);
  fs.mkdirSync(path.dirname(p), { recursive: true });
  // Sorted keys so a regenerated file diffs by content, not by the order the
  // specs happened to run in.
  const sorted = Object.fromEntries(
    Object.keys(golden)
      .sort()
      .map((k) => [k, golden[k]]),
  );
  fs.writeFileSync(p, `${JSON.stringify(sorted, null, 2)}\n`);
}

export function makeWireGolden(feature: string) {
  return function assertWireGolden(key: string, actual: unknown): void {
    const golden = readGolden(feature);

    if (process.env.UPDATE_GOLDEN === '1') {
      golden[key] = actual;
      writeGolden(feature, golden);
      return;
    }

    if (!(key in golden)) {
      throw new Error(
        `Missing golden fixture "${key}" in ${goldenPath(feature)}. ` +
          `Regenerate with UPDATE_GOLDEN=1 npm run test:e2e -- ${feature} ` +
          `after reviewing the contract change.`,
      );
    }

    expect(actual).toEqual(golden[key]);
  };
}

/**
 * Replaces server-generated values (ids, timestamps) with fixed placeholders so
 * the fixture is stable across runs while every OTHER key and value stays
 * byte-identical to what the backend emitted. Pass the actual values observed
 * in the response — not a regex over the shape, which would also rewrite real
 * contract data.
 */
export function normalizeValues<T>(value: T, ...values: string[]): T {
  let json = JSON.stringify(value);
  for (const v of values) {
    if (!v) continue;
    json = json.split(v).join('<normalized>');
  }
  return JSON.parse(json);
}

/** Replaces every ISO-8601 timestamp with a placeholder. */
export function normalizeTimestamps<T>(value: T): T {
  const json = JSON.stringify(value).replace(
    /\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z/g,
    '<timestamp>',
  );
  return JSON.parse(json);
}
