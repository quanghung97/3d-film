import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';

const SRC_DIR = join(__dirname, '..', 'src');

const FORBIDDEN_SUBSTRINGS = [
  'knowledge_base',
  'modules/charts',
  'modules/dasha',
  'modules/panchanga',
  'interpretation/services',
];

function walkTsFiles(dir: string): string[] {
  const entries = readdirSync(dir);
  const files: string[] = [];
  for (const entry of entries) {
    const full = join(dir, entry);
    if (statSync(full).isDirectory()) {
      files.push(...walkTsFiles(full));
    } else if (full.endsWith('.ts')) {
      files.push(full);
    }
  }
  return files;
}

describe('IP boundary — sdk/src must never reference backend business logic', () => {
  const files = walkTsFiles(SRC_DIR);

  it('finds at least one source file to check (guards against a no-op test)', () => {
    expect(files.length).toBeGreaterThan(0);
  });

  it.each(files)('%s contains none of the forbidden references', (file) => {
    const content = readFileSync(file, 'utf8');
    for (const forbidden of FORBIDDEN_SUBSTRINGS) {
      expect(content).not.toContain(forbidden);
    }
  });
});
