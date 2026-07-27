import { execSync } from 'node:child_process';
import { mkdtempSync, readdirSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const SDK_ROOT = join(__dirname, '..');

/**
 * Proves the packed tarball actually ships a usable `JyotishClient` —
 * i.e. package.json's `main`/`types`/`files` are correct, not just that
 * `ts-node`/`jest` can resolve things from source.
 */
describe('npm pack smoke test', () => {
  it('produces an installable tarball that exports JyotishClient', () => {
    // Ensure dist/ is fresh before packing.
    execSync('npm run build', { cwd: SDK_ROOT, stdio: 'pipe' });

    const packOutDir = mkdtempSync(join(tmpdir(), 'jyotish-sdk-pack-'));
    const installDir = mkdtempSync(join(tmpdir(), 'jyotish-sdk-install-'));

    try {
      execSync(`npm pack --pack-destination "${packOutDir}"`, { cwd: SDK_ROOT, stdio: 'pipe' });
      const tarball = readdirSync(packOutDir).find((f) => f.endsWith('.tgz'));
      expect(tarball).toBeDefined();

      execSync(`npm init -y`, { cwd: installDir, stdio: 'pipe' });
      execSync(`npm install "${join(packOutDir, tarball as string)}"`, {
        cwd: installDir,
        stdio: 'pipe',
      });

      // eslint-disable-next-line @typescript-eslint/no-var-requires
      const installed = require(join(installDir, 'node_modules', '@hungtq', 'vedic-sdk'));
      expect(typeof installed.JyotishClient).toBe('function');
    } finally {
      rmSync(packOutDir, { recursive: true, force: true });
      rmSync(installDir, { recursive: true, force: true });
    }
  }, 60_000);
});
