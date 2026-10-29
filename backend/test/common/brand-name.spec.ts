// @ts-nocheck
/**
 * Static brand guard — no Nest app, no env required.
 *
 * Applied migrations are excluded: they keep the historical identifiers they
 * already ran with (e.g. the com.geniport.lifelight.* → astara rename).
 */

import * as fs from 'fs';
import * as path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const SRC_DIR = path.resolve(__dirname, '../../src');
const I18N_DIR = path.join(SRC_DIR, 'i18n');
const MIGRATIONS_DIR = path.join(SRC_DIR, 'migrations');

function collectFiles(dir: string): string[] {
  return fs.readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      return full === MIGRATIONS_DIR ? [] : collectFiles(full);
    }
    return /\.(ts|json)$/.test(entry.name) ? [full] : [];
  });
}

const locales = fs
  .readdirSync(I18N_DIR, { withFileTypes: true })
  .filter((entry) => entry.isDirectory())
  .map((entry) => entry.name);

describe('brand name', () => {
  it('backend source outside migrations never says LifeLight', () => {
    const files = collectFiles(SRC_DIR);
    expect(files.length).toBeGreaterThan(100);
    const offenders = files
      .filter((file) => /life[\s_-]?light/i.test(fs.readFileSync(file, 'utf8')))
      .map((file) => path.relative(SRC_DIR, file));
    expect(offenders).toEqual([]);
  });

  it('scans every locale folder', () => {
    expect(locales).toEqual(expect.arrayContaining(['en', 'vi']));
  });

  it.each(locales)('%s generic push title is Astara', (lang) => {
    const push = JSON.parse(
      fs.readFileSync(path.join(I18N_DIR, lang, 'push.json'), 'utf8'),
    );
    expect(push.updateAvailable.title).toBe('Astara');
    expect(push.updateAvailable.body).toContain('Astara');
  });
});
