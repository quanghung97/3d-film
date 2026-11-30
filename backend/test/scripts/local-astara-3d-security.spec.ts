// @ts-nocheck
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const backend = fileURLToPath(new URL('../../', import.meta.url));

describe('local Astara 3D database preflight', () => {
  const temporaryDirectories = [];

  afterEach(() => {
    for (const directory of temporaryDirectories.splice(0)) {
      fs.rmSync(directory, { recursive: true, force: true });
    }
  });

  test('rejects a PostgreSQL mapping exposed beyond loopback', () => {
    const result = runVerification({ hostIp: '0.0.0.0' });

    expect(result.status).toBe(1);
    expect(result.stderr).toContain('The local test database must be');
    expect(result.stdout).toBe('');
  });

  test('rejects an unexpected database identity before contacting the API', () => {
    const result = runVerification({ databaseIdentity: 'astara|postgres' });

    expect(result.status).toBe(1);
    expect(result.stderr).toContain(
      'The local PostgreSQL database identity did not match the fixture target.',
    );
    expect(result.stdout).toBe('');
  });

  function runVerification({
    hostIp = '127.0.0.1',
    databaseIdentity = 'astara_3d_test|astara_3d',
  } = {}) {
    const temporaryDirectory = fs.mkdtempSync(
      path.join(os.tmpdir(), 'astara-3d-security-test-'),
    );
    temporaryDirectories.push(temporaryDirectory);
    const fakeBin = path.join(temporaryDirectory, 'bin');
    fs.mkdirSync(fakeBin, { mode: 0o700 });
    const fakeDockerPath = path.join(fakeBin, 'docker');
    const config = {
      Name: 'astara-3d-postgres',
      Config: {
        Image: 'docker.io/library/postgres:16-alpine',
        Env: [
          'POSTGRES_USER=astara_3d',
          'POSTGRES_PASSWORD=local-test-only',
          'POSTGRES_DB=astara_3d_test',
          'PGDATA=/var/lib/postgresql/data',
        ],
        Labels: null,
      },
      HostConfig: {
        NetworkMode: 'bridge',
        PortBindings: {
          '5432/tcp': [{ HostIp: hostIp, HostPort: '55432' }],
        },
      },
      State: { Running: true },
      Mounts: [
        {
          Type: 'volume',
          Name: 'astara-3d-postgres-data',
          Destination: '/var/lib/postgresql/data',
        },
      ],
    };
    fs.writeFileSync(
      fakeDockerPath,
      [
        '#!/usr/bin/env node',
        'const [command] = process.argv.slice(2);',
        `if (command === 'inspect') process.stdout.write(${JSON.stringify(JSON.stringify([config]))});`,
        `else if (command === 'exec') process.stdout.write(${JSON.stringify(`${databaseIdentity}\n`)});`,
        'else process.exit(2);',
        '',
      ].join('\n'),
      { mode: 0o700 },
    );

    return spawnSync(
      process.execPath,
      [path.resolve(backend, 'scripts/local-astara-3d.cjs'), 'verify'],
      {
        cwd: backend,
        encoding: 'utf8',
        env: {
          ...process.env,
          PATH: `${fakeBin}${path.delimiter}${process.env.PATH}`,
          TMPDIR: temporaryDirectory,
        },
      },
    );
  }
});
