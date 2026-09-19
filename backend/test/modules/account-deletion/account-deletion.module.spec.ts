// @ts-nocheck
import { MODULE_METADATA } from '@nestjs/common/constants';

import { AccountDeletionModule } from '@/modules/account-deletion/account-deletion.module';
import { AccountDeletionService } from '@/modules/account-deletion/services/account-deletion.service';
import { PurgeExecutorService } from '@/modules/account-deletion/services/purge-executor.service';
import { ResidueCheckerService } from '@/modules/account-deletion/services/residue-checker.service';
import { SessionModule } from '@/modules/auth/session.module';
import { AuthModule } from '@/modules/auth/auth.module';
import {
  LINEAGE_DETACHER,
  OUTBOX,
  QUOTA_IDENTITY,
  SESSION_REVOKER,
} from '@/modules/account-deletion/interfaces';

/**
 * The deletion lifecycle depends on four collaborators through STRING TOKENS.
 * An unbound token type-checks perfectly and only explodes at runtime, on the
 * first real `DELETE /users/me` — which is exactly the state this module was in
 * before this spec: three of the four ports were declared and never bound, so
 * the endpoint was wired but non-functional.
 *
 * Metadata inspection rather than `Test.createTestingModule().compile()`,
 * matching payment.module.spec.ts — compiling would require a live
 * EntityManager for MikroORM's repository factory, which turns a wiring check
 * into a database test.
 */
describe('AccountDeletionModule wiring', () => {
  const providers = Reflect.getMetadata(
    MODULE_METADATA.PROVIDERS,
    AccountDeletionModule,
  );
  const imports = Reflect.getMetadata(
    MODULE_METADATA.IMPORTS,
    AccountDeletionModule,
  );

  const boundTokens = providers
    .filter((p) => typeof p === 'object' && p.provide)
    .map((p) => p.provide);

  it.each([
    ['SESSION_REVOKER', SESSION_REVOKER],
    ['QUOTA_IDENTITY', QUOTA_IDENTITY],
    ['OUTBOX', OUTBOX],
    ['LINEAGE_DETACHER', LINEAGE_DETACHER],
  ])('binds the %s port', (_name, token) => {
    expect(boundTokens).toContain(token);
  });

  it('provides the three deletion services', () => {
    expect(providers).toContain(AccountDeletionService);
    expect(providers).toContain(PurgeExecutorService);
    expect(providers).toContain(ResidueCheckerService);
  });

  it('imports SessionModule rather than the whole AuthModule', () => {
    // Importing AuthModule here would close the cycle
    // users -> account-deletion -> auth -> users, and Nest would fail to boot
    // with "Cannot access 'AccountDeletionModule' before initialization".
    // SessionModule is the narrow leaf that keeps the graph a DAG.
    expect(imports).toContain(SessionModule);
    expect(imports).not.toContain(AuthModule);
  });
});
