// @ts-nocheck
import { jest } from '@jest/globals';
import { JournalLeaseService } from '@/modules/journal/services/journal-lease.service';
import { AuthSession } from '@/modules/auth/entities/auth-session.entity';
import { JournalLease } from '@/modules/journal/entities/journal-lease.entity';

const USER = '11111111-1111-1111-1111-111111111111';
const FAMILY_A = '22222222-2222-2222-2222-222222222222';
const FAMILY_B = '33333333-3333-3333-3333-333333333333';
const SID_A = '44444444-4444-4444-4444-444444444444';
const SID_ROTATED = '55555555-5555-5555-5555-555555555555';
const SID_B = '66666666-6666-6666-6666-666666666666';

describe('JournalLeaseService', () => {
  const rows = new Map();
  const sessions = new Map([
    [SID_A, { userId: USER, familyId: FAMILY_A }],
    [SID_ROTATED, { userId: USER, familyId: FAMILY_A }],
    [SID_B, { userId: USER, familyId: FAMILY_B }],
  ]);
  const em = {
    findOne: jest.fn(async (entity, where) => {
      if (entity === AuthSession) {
        const session = sessions.get(where.id);
        return session?.userId === where.userId ? session : null;
      }
      if (entity === JournalLease) return rows.get(where.familyId) ?? null;
      return null;
    }),
    nativeUpdate: jest.fn(async (entity, where, values) => {
      if (entity !== JournalLease) return 0;
      const row = rows.get(where.familyId);
      if (!row || (where.leaseId && row.leaseId !== where.leaseId)) return 0;
      if (where.expiresAt?.$gt && row.expiresAt <= where.expiresAt.$gt)
        return 0;
      Object.assign(row, values);
      return 1;
    }),
    upsert: jest.fn(async (entity, values) => {
      rows.set(values.familyId, { ...values });
    }),
  };
  const service = new JournalLeaseService(em as any);

  beforeEach(() => {
    rows.clear();
    jest.clearAllMocks();
  });

  it('isolates families, resolves rotated sid, and rejects missing sid', async () => {
    const { leaseId } = await service.grant(USER, SID_A);
    await expect(service.status(USER, SID_B)).resolves.toEqual({
      unlocked: false,
      leaseId: null,
      unlockedUntil: null,
    });
    await expect(
      service.assertAndSlide(USER, SID_B, leaseId),
    ).rejects.toMatchObject({ code: 'AUTH-013' });
    await expect(
      service.assertAndSlide(USER, SID_ROTATED, leaseId),
    ).resolves.toBeDefined();
    await expect(
      service.assertAndSlide(USER, undefined, leaseId),
    ).rejects.toMatchObject({ code: 'AUTH-013' });
  });

  it('rejects stale keepalive but idempotently ignores stale lock without affecting new unlock', async () => {
    const first = await service.grant(USER, SID_A);
    const next = await service.grant(USER, SID_A);
    expect(next.leaseId).not.toBe(first.leaseId);
    await expect(
      service.assertAndSlide(USER, SID_A, first.leaseId),
    ).rejects.toMatchObject({ code: 'AUTH-013' });
    await expect(service.lock(USER, SID_A, first.leaseId)).resolves.toEqual({
      locked: true,
    });
    await expect(
      service.assertAndSlide(USER, SID_A, next.leaseId),
    ).resolves.toBeDefined();
    await service.lock(USER, SID_A, next.leaseId);
    await expect(
      service.assertAndSlide(USER, SID_A, next.leaseId),
    ).rejects.toMatchObject({ code: 'AUTH-013' });
  });

  it('slides an active lease, but does not resurrect an expired lease', async () => {
    const issued = await service.grant(USER, SID_A);
    rows.get(FAMILY_A).expiresAt = new Date(Date.now() - 1);
    await expect(
      service.assertAndSlide(USER, SID_A, issued.leaseId),
    ).rejects.toMatchObject({ code: 'AUTH-013' });
    await expect(service.status(USER, SID_A)).resolves.toMatchObject({
      unlocked: false,
    });
  });

  it('never trusts a session id from a different account', async () => {
    await expect(service.grant('other-user', SID_A)).rejects.toMatchObject({
      code: 'AUTH-013',
    });
  });
});
