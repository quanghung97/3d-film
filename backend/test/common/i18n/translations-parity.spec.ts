// @ts-nocheck
/**
 * Static parity guard — no Nest app, no Redis, no env required.
 *
 * Asserts:
 * 1. en/errors.json and vi/errors.json are valid JSON with IDENTICAL key sets.
 * 2. Every error code actually thrown in src/ is present in both files.
 * 3. No translation value is an empty string.
 *
 * Thrown-code discovery: scans src/**\/*.ts with two regex patterns:
 *   - new AppException('CODE'  (direct throw sites)
 *   - code: 'CODE'             (OVER_LIMIT_ERROR map entries in quota.service.ts)
 * This makes the test self-maintaining: add a new throw site in src/ and the
 * test will fail until you add the translation.
 */

import * as fs from 'fs';
import * as path from 'path';
import { fileURLToPath } from 'url';

// ESM-safe __dirname equivalent (ts-jest runs with useESM: true)
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const SRC_DIR = path.resolve(__dirname, '../../../src');
const EN_FILE = path.resolve(SRC_DIR, 'i18n/en/errors.json');
const VI_FILE = path.resolve(SRC_DIR, 'i18n/vi/errors.json');

/** Recursively collect all .ts file paths under a directory. */
function collectTsFiles(dir: string): string[] {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  const files: string[] = [];
  for (const entry of entries) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...collectTsFiles(full));
    } else if (entry.isFile() && entry.name.endsWith('.ts')) {
      files.push(full);
    }
  }
  return files;
}

/** Extract all error codes referenced in src/ via the two known throw patterns. */
function collectThrownCodes(): Set<string> {
  const codes = new Set<string>();
  // Matches: new AppException('CODE'  or  new AppException("CODE"
  const appExceptionRe = /new AppException\(['"]([A-Z0-9_-]+)['"]/g;
  // Matches: code: 'CODE'  or  code: "CODE" — intentionally broad so it catches
  // the OVER_LIMIT_ERROR quota-map literals (e.g. code: 'PRAC-002'). Trade-off:
  // any future non-error `code: 'X'` literal in src/ would also force a
  // translation key to exist for X. Acceptable given the catalog convention.
  const codeMapRe = /\bcode:\s*['"]([A-Z0-9_-]+)['"]/g;

  for (const file of collectTsFiles(SRC_DIR)) {
    const content = fs.readFileSync(file, 'utf8');
    for (const re of [appExceptionRe, codeMapRe]) {
      re.lastIndex = 0;
      let m: RegExpExecArray | null;
      while ((m = re.exec(content)) !== null) {
        codes.add(m[1]);
      }
    }
  }
  return codes;
}

describe('i18n translations parity', () => {
  let enKeys: Set<string>;
  let viKeys: Set<string>;
  let enTranslations: Record<string, string>;
  let viTranslations: Record<string, string>;

  beforeAll(() => {
    enTranslations = JSON.parse(fs.readFileSync(EN_FILE, 'utf8')) as Record<
      string,
      string
    >;
    viTranslations = JSON.parse(fs.readFileSync(VI_FILE, 'utf8')) as Record<
      string,
      string
    >;
    enKeys = new Set(Object.keys(enTranslations));
    viKeys = new Set(Object.keys(viTranslations));
  });

  it('en/errors.json and vi/errors.json parse as valid JSON', () => {
    // If beforeAll threw, this test would already fail — explicit smoke check.
    expect(typeof enTranslations).toBe('object');
    expect(typeof viTranslations).toBe('object');
  });

  it('en and vi have identical key sets', () => {
    const onlyInEn = [...enKeys].filter((k) => !viKeys.has(k));
    const onlyInVi = [...viKeys].filter((k) => !enKeys.has(k));
    expect(onlyInEn).toEqual([]);
    expect(onlyInVi).toEqual([]);
  });

  it('every error code thrown in src/ is present in en/errors.json', () => {
    const thrown = collectThrownCodes();
    // Floor guard: prevent a vacuous pass if the scan breaks (bad regex / wrong
    // SRC_DIR) and returns an empty set. Real count is 10; 6 is a safe floor.
    expect(thrown.size).toBeGreaterThanOrEqual(6);
    const missing = [...thrown].filter((code) => !enKeys.has(code));
    expect(missing).toEqual([]);
  });

  it('every error code thrown in src/ is present in vi/errors.json', () => {
    const thrown = collectThrownCodes();
    // Floor guard: prevent a vacuous pass if the scan breaks (bad regex / wrong
    // SRC_DIR) and returns an empty set. Real count is 10; 6 is a safe floor.
    expect(thrown.size).toBeGreaterThanOrEqual(6);
    const missing = [...thrown].filter((code) => !viKeys.has(code));
    expect(missing).toEqual([]);
  });

  it('no translation value is an empty string (en)', () => {
    const empties = Object.entries(enTranslations)
      .filter(([, v]) => v === '')
      .map(([k]) => k);
    expect(empties).toEqual([]);
  });

  it('no translation value is an empty string (vi)', () => {
    const empties = Object.entries(viTranslations)
      .filter(([, v]) => v === '')
      .map(([k]) => k);
    expect(empties).toEqual([]);
  });
});
