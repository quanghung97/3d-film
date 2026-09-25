// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { ResidueCheckerService } from '@/modules/account-deletion/services/residue-checker.service';
import {
  DATA_DISPOSITION_REGISTRY,
  DataDisposition,
  LocatedByKind,
} from '@/modules/account-deletion/registry/data-disposition.registry';
import { mockPinoLoggers } from '../../../config/logger-stub';

/**
 * The gate that stands between a purge and deleting the `users` row.
 *
 * Its whole reason to exist: the schema has almost no referential integrity to
 * `users` (one FK, ON DELETE SET NULL), so `DELETE FROM users` SUCCEEDS and
 * silently orphans 33 tables. Nothing in the database will stop a partial
 * purge from looking complete. This checker is the only thing that can.
 *
 * It is deliberately built to FAIL CLOSED: anything it cannot positively prove
 * clean blocks certification. "We could not determine whether this is user
 * data" and "this is not user data" are different claims, and only the second
 * one permits deleting the account record.
 */
describe('ResidueCheckerService.verify', () => {
  const USER_ID = 'user-uuid-1';

  /**
   * EM double that answers a count per table. Unlisted tables count 0 (clean).
   */
  function buildEm(counts: Record<string, number> = {}) {
    const queried: string[] = [];
    const em = {
      getConnection: () => ({
        execute: jest.fn((sql: string) => {
          // The unresolved-infrastructure probe is identified by its
          // subject_unresolved predicate, not by a FROM table — it aggregates
          // across both infra tables in one statement.
          if (/subject_unresolved/i.test(sql)) {
            return Promise.resolve([
              { count: String(counts.__unresolved__ ?? 0) },
            ]);
          }
          const match = /from\s+"?([a-z_]+)"?/i.exec(sql);
          const table = match?.[1] ?? 'unknown';
          queried.push(table);
          return Promise.resolve([{ count: String(counts[table] ?? 0) }]);
        }),
      }),
    };
    em.execute = em.getConnection().execute;
    return { em, queried };
  }

  const buildService = async (em: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        ResidueCheckerService,
        { provide: EntityManager, useValue: em },
        ...mockPinoLoggers('ResidueCheckerService'),
      ],
    }).compile();
    return moduleRef.get(ResidueCheckerService);
  };

  it('certifies clean when no attributable row remains', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    const result = await service.verify(USER_ID);

    expect(result.clean).toBe(true);
    expect(result.residues).toEqual([]);
  });

  it('refuses to certify when ANY DELETE table still holds a row', async () => {
    // One leftover journal entry must block the users row. A purge that is
    // 99% complete is not complete.
    const { em } = buildEm({ journal_entries: 1 });
    const service = await buildService(em);

    const result = await service.verify(USER_ID);

    expect(result.clean).toBe(false);
    expect(result.residues).toContainEqual(
      expect.objectContaining({ table: 'journal_entries', rows: 1 }),
    );
  });

  it('checks EVERY table the registry marks DELETE or RE_KEY', async () => {
    // The checker must be driven by the registry, not by a hand-maintained
    // list that can silently drift from it.
    const { em, queried } = buildEm();
    const service = await buildService(em);

    await service.verify(USER_ID);

    const expected = DATA_DISPOSITION_REGISTRY.filter(
      (e) =>
        e.disposition === DataDisposition.DELETE ||
        e.disposition === DataDisposition.RE_KEY,
    )
      .filter((e) => e.locatedBy.kind !== LocatedByKind.SELF)
      .map((e) => e.table);

    for (const table of expected) {
      expect(queried).toContain(table);
    }
  });

  it('does not count the users row before the final delete step', async () => {
    const { em, queried } = buildEm({ users: 1 });
    const service = await buildService(em);

    const result = await service.verify(USER_ID);

    expect(result.clean).toBe(true);
    expect(queried).not.toContain('users');
  });

  it('never queries a RETAIN table — those are approved to survive', async () => {
    const { em, queried } = buildEm();
    const service = await buildService(em);

    await service.verify(USER_ID);

    const retained = DATA_DISPOSITION_REGISTRY.filter(
      (e) => e.disposition === DataDisposition.RETAIN,
    ).map((e) => e.table);

    for (const table of retained) {
      expect(queried).not.toContain(table);
    }
  });

  it('blocks certification while any infrastructure row is subject_unresolved', async () => {
    // Task 3a's rule: inability to resolve ownership is NOT evidence that a
    // row is non-user data. An unresolved row might belong to this user and
    // nobody has looked, so the purge cannot be called complete.
    const { em } = buildEm({ __unresolved__: 3 });
    const service = await buildService(em);

    const result = await service.verify(USER_ID);

    expect(result.clean).toBe(false);
    expect(result.residues).toContainEqual(
      expect.objectContaining({ reason: 'subject_unresolved' }),
    );
  });

  it('reports every residue, not just the first', async () => {
    // An operator triaging a failed purge needs the whole picture in one pass.
    const { em } = buildEm({ journal_entries: 2, conversations: 1 });
    const service = await buildService(em);

    const result = await service.verify(USER_ID);

    expect(result.residues).toHaveLength(2);
  });

  it('fails closed when a residue query itself errors', async () => {
    // A checker that treats "the query blew up" as "nothing found" would
    // certify an unpurged account. That is the worst possible failure mode.
    const em = {
      execute: jest.fn(() => Promise.reject(new Error('connection lost'))),
    };
    const service = await buildService(em);

    const result = await service.verify(USER_ID);

    expect(result.clean).toBe(false);
  });
});
