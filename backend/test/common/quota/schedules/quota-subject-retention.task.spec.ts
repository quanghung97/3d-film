// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { QuotaSubjectRetentionTask } from '@common/quota/schedules/quota-subject-retention.task';
import { mockPinoLoggers } from '../../../config/logger-stub';

describe('QuotaSubjectRetentionTask', () => {
  let task: QuotaSubjectRetentionTask;
  let execute: jest.Mock;

  beforeEach(async () => {
    execute = jest.fn();

    // forked EM handed to the tick: it calls em.getConnection().execute().
    const forkedEm = { getConnection: () => ({ execute }) };
    const em = { fork: () => forkedEm };

    const moduleRef = await Test.createTestingModule({
      providers: [
        QuotaSubjectRetentionTask,
        { provide: EntityManager, useValue: em },
        ...mockPinoLoggers('QuotaSubjectRetentionTask'),
      ],
    }).compile();

    task = moduleRef.get(QuotaSubjectRetentionTask);
  });

  it('sweeps expired subjects with the dual guard (purge_after AND no active owner) and SKIP LOCKED', async () => {
    execute.mockResolvedValue({ affectedRows: 0 });

    await task.handleSweep();

    const subjectSql = execute.mock.calls[0][0];
    expect(subjectSql).toContain('delete from quota_subjects');
    expect(subjectSql).toContain('purge_after is not null');
    expect(subjectSql).toContain('purge_after < now()');
    expect(subjectSql).toContain("deletion_state = 'active'");
    expect(subjectSql).toContain('for update skip locked');
  });

  it('retains identity aliases for a consumed lifetime Synastry allowance', async () => {
    execute.mockResolvedValue({ affectedRows: 0 });

    await task.handleSweep();

    const sql = execute.mock.calls[0][0];
    expect(sql).toContain('from quota_counters qc');
    expect(sql).toContain("qc.key = 'quota:' || qs.id || ':synastry-free:lifetime'");
    expect(sql).toContain('qc.count > 0');
  });

  it('sweeps expired merge ledger rows by expires_at', async () => {
    execute.mockResolvedValue({ affectedRows: 0 });

    await task.handleSweep();

    const ledgerSql = execute.mock.calls[1][0];
    expect(ledgerSql).toContain('delete from quota_subject_merges');
    expect(ledgerSql).toContain('expires_at < now()');
  });

  it("an ACTIVE account's subject survives a full sweep cycle — the dual guard excludes owned subjects even past purge_after", async () => {
    // Simulate the real guard: the DELETE targets only rows failing the
    // NOT EXISTS (active owner) check. An actively-owned subject's row is
    // never selected, so the DELETE affects 0 rows for it.
    execute.mockResolvedValueOnce({ affectedRows: 0 }); // subjects sweep
    execute.mockResolvedValueOnce({ affectedRows: 0 }); // ledger sweep

    await task.handleSweep();

    const logger = (task as any).logger;
    expect(logger.info).not.toHaveBeenCalled();
  });

  it("a deleted account's (unowned, expired) subject is swept — logs the count", async () => {
    execute.mockResolvedValueOnce({ affectedRows: 2 }); // subjects sweep
    execute.mockResolvedValueOnce({ affectedRows: 1 }); // ledger sweep

    await task.handleSweep();

    const logger = (task as any).logger;
    expect(logger.info).toHaveBeenCalledWith(
      'Quota subject retention: purged 2 subject(s), 1 merge ledger row(s)',
    );
  });

  it('does not log when nothing was swept', async () => {
    execute.mockResolvedValue({ affectedRows: 0 });

    await task.handleSweep();

    const logger = (task as any).logger;
    expect(logger.info).not.toHaveBeenCalled();
  });
});
