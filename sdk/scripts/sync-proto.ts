import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

/**
 * Keeps `sdk/proto/interpretation-chat.proto` honest against the backend's
 * source-of-truth proto. The backend proto is never generated from the SDK
 * copy — this only flows backend -> sdk.
 */
export const BACKEND_PROTO_PATH = join(
  __dirname,
  '..',
  '..',
  'backend',
  'src',
  'modules',
  'interpretation',
  'proto',
  'interpretation-chat.proto',
);

export const SDK_PROTO_PATH = join(__dirname, '..', 'proto', 'interpretation-chat.proto');

export function syncProto(opts: { check: boolean }): void {
  const backendContent = readFileSync(BACKEND_PROTO_PATH, 'utf8');

  if (opts.check) {
    const sdkContent = readFileSync(SDK_PROTO_PATH, 'utf8');
    if (backendContent !== sdkContent) {
      throw new Error(
        `Proto drift detected: "${SDK_PROTO_PATH}" no longer matches "${BACKEND_PROTO_PATH}". ` +
          `Run "npm run sync-proto" in sdk/ to update the copy.`,
      );
    }
    return;
  }

  writeFileSync(SDK_PROTO_PATH, backendContent, 'utf8');
}

// Allow running as a CLI: `ts-node scripts/sync-proto.ts` (writes) or with
// `--check` (throws on drift, used by the test suite / CI).
if (require.main === module) {
  const check = process.argv.includes('--check');
  syncProto({ check });
  if (!check) {
    // eslint-disable-next-line no-console
    console.log(`Synced ${SDK_PROTO_PATH} from ${BACKEND_PROTO_PATH}`);
  }
}
