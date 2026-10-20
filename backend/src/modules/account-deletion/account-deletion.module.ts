import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { OutboxModule, OutboxService } from '@common/outbox';
import { userSchema } from '@/modules/users/entities/user.entity';
import { userOAuthIdentitySchema } from '@/modules/users/entities/user-oauth-identity.entity';
import { deviceTokenSchema } from '@/modules/notifications/entities/device-token.entity';
import { accountDeletionRequestSchema } from './entities/account-deletion-request.entity';
import { providerRevocationJobSchema } from './entities/provider-revocation-job.entity';
import { SessionModule } from '@/modules/auth/session.module';
import { SessionService } from '@/modules/auth/services/session.service';
import { subscriptionLineageSchema } from '@/modules/payment/entities/subscription-lineage.entity';
import { quotaSubjectSchema } from '@common/quota/entities';
import { AccountDeletionService } from './services/account-deletion.service';
import { AccountRecoveryService } from './services/account-recovery.service';
import { PurgeExecutorService } from './services/purge-executor.service';
import { ResidueCheckerService } from './services/residue-checker.service';
import { RevocationEnqueueService } from './services/revocation-enqueue.service';
import {
  LineageDetacherAdapter,
  QuotaIdentityResolverAdapter,
} from './services/deletion-collaborator.adapters';
import {
  LINEAGE_DETACHER,
  OUTBOX,
  QUOTA_IDENTITY,
  SESSION_REVOKER,
} from './interfaces';

/**
 * Account deactivation, explicit recovery and deferred permanent erasure.
 * Final erasure reuses the transactional purge and residue checker.
 *
 * Collaborators are bound by token rather than imported directly: auth, quota
 * and payment all participate in a deletion, and importing their services here
 * would create cycles (auth already depends on users, payment already depends
 * on users). This module owns the contract; each provider binds its own
 * implementation.
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      accountDeletionRequestSchema,
      providerRevocationJobSchema,
      userSchema,
      deviceTokenSchema,
      userOAuthIdentitySchema,
      subscriptionLineageSchema,
      quotaSubjectSchema,
    ]),
    OutboxModule,
    // SessionService only — revoking every session is what makes the account
    // unusable the moment DELETE /users/me returns. Importing the full
    // AuthModule here would close the cycle users -> account-deletion -> auth
    // -> users; SessionModule is the leaf slice that keeps the graph a DAG.
    SessionModule,
  ],
  providers: [
    AccountDeletionService,
    AccountRecoveryService,
    PurgeExecutorService,
    ResidueCheckerService,
    RevocationEnqueueService,
    // Collaborator ports. Bound here rather than imported directly by the
    // service so auth/quota/payment can participate without import cycles.
    { provide: OUTBOX, useExisting: OutboxService },
    { provide: SESSION_REVOKER, useExisting: SessionService },
    { provide: QUOTA_IDENTITY, useClass: QuotaIdentityResolverAdapter },
    { provide: LINEAGE_DETACHER, useClass: LineageDetacherAdapter },
  ],
  exports: [
    OUTBOX,
    AccountDeletionService,
    AccountRecoveryService,
    RevocationEnqueueService,
    PurgeExecutorService,
    ResidueCheckerService,
  ],
})
export class AccountDeletionModule {}
