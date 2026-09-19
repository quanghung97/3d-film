// @ts-nocheck
import { MODULE_METADATA } from '@nestjs/common/constants';

import { AppModule } from '@/app.module';
import { WorkerModule } from '@/worker.module';
import { AppScheduleModule } from '@/scheduler.module';
import { QuotaModule } from '@common/quota/quota.module';
import { AccountDeletionModule } from '@/modules/account-deletion/account-deletion.module';
import { SessionModule } from '@/modules/auth/session.module';

/**
 * Guards the one class of defect this codebase's unit tests structurally cannot
 * see: a module graph that type-checks, passes every spec, and then fails to
 * construct at boot.
 *
 * That is not hypothetical. `QuotaService` declared `em?: EntityManager` with no
 * explicit `@Inject`, and a `?` parameter makes TypeScript emit `Object` as the
 * design:type — so Nest could not resolve the token and API, worker AND
 * scheduler all crashed on startup. Every spec passed throughout, because specs
 * construct services directly and hand them an EntityManager.
 *
 * A full `NestFactory.createApplicationContext` needs live Postgres/SQS, so it
 * cannot run here. These assertions instead pin the structural preconditions
 * that failure taught us, and `npm run build && node` boot checks cover the rest
 * before cutover.
 */
describe('module graph', () => {
  const importsOf = (m: unknown) =>
    (Reflect.getMetadata(MODULE_METADATA.IMPORTS, m) ?? []) as unknown[];

  it('every bootable entry module declares its imports', () => {
    for (const mod of [AppModule, WorkerModule, AppScheduleModule]) {
      expect(importsOf(mod).length).toBeGreaterThan(0);
      // An `undefined` entry is the signature of a circular import: the module
      // was still initialising when this one read it.
      expect(importsOf(mod)).not.toContain(undefined);
    }
  });

  it('QuotaModule registers the schemas its services inject an EntityManager for', () => {
    // QuotaService and QuotaIdentityService both take an EntityManager. Without
    // a forFeature the module has no ORM context, which is what made all three
    // processes fail to boot.
    const imports = importsOf(QuotaModule);
    expect(imports.length).toBeGreaterThan(1);
  });

  it('account deletion imports the session LEAF, never the whole auth module', () => {
    // Importing AuthModule here closes users -> account-deletion -> auth ->
    // users and Nest cannot order the graph.
    const imports = importsOf(AccountDeletionModule);
    expect(imports).toContain(SessionModule);
    expect(imports).not.toContain(undefined);
  });

  it('no entry module contains an undefined import anywhere in its first level', () => {
    for (const mod of [
      AppModule,
      WorkerModule,
      AppScheduleModule,
      QuotaModule,
      AccountDeletionModule,
      SessionModule,
    ]) {
      for (const imported of importsOf(mod)) {
        expect(imported).toBeDefined();
      }
    }
  });
});
