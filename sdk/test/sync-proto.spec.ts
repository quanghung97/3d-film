import { readFileSync, writeFileSync } from 'node:fs';
import { syncProto, SDK_PROTO_PATH } from '../scripts/sync-proto';

describe('syncProto', () => {
  it('resolves without throwing when the sdk proto matches the backend proto', () => {
    expect(() => syncProto({ check: true })).not.toThrow();
  });

  it('throws naming both paths when the sdk proto diverges from the backend proto', () => {
    const original = readFileSync(SDK_PROTO_PATH, 'utf8');
    writeFileSync(SDK_PROTO_PATH, `${original}\n// drift`, 'utf8');
    try {
      expect(() => syncProto({ check: true })).toThrow(/interpretation-chat\.proto/);
    } finally {
      writeFileSync(SDK_PROTO_PATH, original, 'utf8');
    }
  });
});
