// @ts-nocheck
import { readdirSync, readFileSync, statSync } from 'fs';
import { join } from 'path';
import { lifeMapGenerationLeaseSchema } from '@/modules/life-map/entities/life-map-generation-lease.entity';
import {
  DATA_DISPOSITION_BY_TABLE,
  DATA_DISPOSITION_REGISTRY,
  DataDisposition,
  LocatedByKind,
  PurgePhase,
} from '@/modules/account-deletion/registry';

/**
 * Enumerates every `tableName:` declared under `src/**\/*.entity.ts` and fails
 * if any of them lacks a disposition in the registry. This is the mechanism
 * that stops a future engineer from silently orphaning user data when they add
 * a table and forget the registry entry.
 */
function findEntityFiles(dir: string): string[] {
  const entries = readdirSync(dir);
  const files: string[] = [];

  for (const entry of entries) {
    const fullPath = join(dir, entry);
    const stat = statSync(fullPath);

    if (stat.isDirectory()) {
      files.push(...findEntityFiles(fullPath));
    } else if (entry.endsWith('.entity.ts')) {
      files.push(fullPath);
    }
  }

  return files;
}

function extractTableNames(filePath: string): string[] {
  const content = readFileSync(filePath, 'utf8');
  const matches = content.matchAll(/tableName:\s*'([a-z_]+)'/g);
  return Array.from(matches, (match) => match[1]);
}

describe('DATA_DISPOSITION_REGISTRY completeness', () => {
  it('declares a disposition for every table in src/**/*.entity.ts', () => {
    const srcDir = join(process.cwd(), 'src');
    const entityFiles = findEntityFiles(srcDir);

    expect(entityFiles.length).toBeGreaterThan(0);

    const tables = entityFiles.flatMap((file) => extractTableNames(file));

    expect(tables.length).toBeGreaterThan(0);

    const missing = tables.filter(
      (table) => !DATA_DISPOSITION_BY_TABLE.has(table),
    );

    expect(missing).toEqual([]);
  });

  it('includes the seven new account-deletion tables', () => {
    const requiredTables = [
      'quota_subjects',
      'quota_identity_aliases',
      'quota_subject_merges',
      'auth_sessions',
      'journal_leases',
      'account_deletion_requests',
      'provider_revocation_jobs',
      'legacy_refresh_consumptions',
    ];

    for (const table of requiredTables) {
      expect(DATA_DISPOSITION_BY_TABLE.has(table)).toBe(true);
    }
  });

  it('keeps direct-column targets as SQL column identifiers', () => {
    const invalidTargets = DATA_DISPOSITION_REGISTRY.filter(
      (entry) =>
        entry.locatedBy.kind === LocatedByKind.DIRECT_COLUMN &&
        !/^[a-z_]+$/.test(entry.locatedBy.detail),
    ).map((entry) => `${entry.table}.${entry.locatedBy.detail}`);

    expect(invalidTargets).toEqual([]);
  });

  it('classifies metadata-only LifeMap generation leases outside the account purge', () => {
    expect(
      DATA_DISPOSITION_BY_TABLE.get('life_map_generation_leases'),
    ).toMatchObject({
      disposition: DataDisposition.RETAIN,
      locatedBy: { kind: LocatedByKind.NOT_APPLICABLE },
      phase: PurgePhase.NOT_PURGED,
    });
    // Adding subject identifiers or narrative payloads requires a new disposition.
    expect(
      Object.keys(lifeMapGenerationLeaseSchema.meta.properties).sort(),
    ).toEqual(['key', 'leaseUntil', 'owner']);
  });

  it('erases owned period results before deleting the account', () => {
    expect(
      DATA_DISPOSITION_BY_TABLE.get('notification_period_caches'),
    ).toMatchObject({
      disposition: DataDisposition.DELETE,
      locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
      phase: PurgePhase.PROFILE_SETTINGS,
    });
  });

  it('erases owned calendar snapshots and pending preparation before deleting the account', () => {
    expect(
      DATA_DISPOSITION_BY_TABLE.get('calendar_month_caches'),
    ).toMatchObject({
      disposition: DataDisposition.DELETE,
      locatedBy: { kind: LocatedByKind.DIRECT_COLUMN, detail: 'user_id' },
      phase: PurgePhase.PROFILE_SETTINGS,
    });
  });
});
