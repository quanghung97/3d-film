import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { authSessionSchema, legacyRefreshConsumptionSchema } from './entities';
import { SessionService } from './services/session.service';

/**
 * Server-side auth sessions, as a LEAF module.
 *
 * Extracted from AuthModule to break a real cycle: account deletion must revoke
 * every session (that is what makes a deleted account instantly unusable), but
 * AuthModule imports UsersModule, and UsersModule needs AccountDeletionModule
 * for `DELETE /users/me` — so importing AuthModule from the deletion side closed
 * the loop `users -> account-deletion -> auth -> users`.
 *
 * The back-edge only ever needed a narrow slice — session revocation — not the
 * whole of auth. So the slice becomes its own module that depends on nothing
 * but its two schemas, and both AuthModule and AccountDeletionModule import it.
 * The graph stays a DAG and no `forwardRef` is required.
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      authSessionSchema,
      legacyRefreshConsumptionSchema,
    ]),
  ],
  providers: [SessionService],
  exports: [SessionService],
})
export class SessionModule {}
