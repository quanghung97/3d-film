// @ts-nocheck
import { randomUUID } from 'node:crypto';
import { INestApplication } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { AuthSession } from '../../src/modules/auth/entities/auth-session.entity';
import { TokenService } from '../../src/common/security/services/token.service';

/**
 * Seeds a live `auth_sessions` row and signs a JWT whose `sid` claim points
 * at it.
 *
 * `AUTH_SESSION_ENFORCEMENT_ENABLED` defaults to true
 * (`src/config/app.config.ts`), so `JwtStrategy` rejects even a well-formed,
 * correctly-signed token unless a matching session row exists — exactly what
 * a real login creates. An e2e spec that only signs a token authenticates in
 * no environment the app actually runs in, and 401s everywhere.
 *
 * Returns the token plus the session id, so a caller that wants to prove
 * revocation behaviour can delete or expire the row mid-spec.
 */
export async function seedAuthSession(
  app: INestApplication,
  em: EntityManager,
  {
    userId,
    email,
    isPremium = false,
    label = 'e2e',
    expiresAt = new Date(Date.now() + 60 * 60 * 1000),
  }: {
    userId: string;
    email: string;
    isPremium?: boolean;
    label?: string;
    expiresAt?: Date;
  },
): Promise<{ token: string; authSessionId: string }> {
  const authSession = em.create(
    AuthSession,
    {
      userId,
      familyId: randomUUID(),
      // Opaque to every read path under test; only its presence matters.
      refreshTokenHash: Buffer.from(`${label}-${randomUUID()}`),
      expiresAt,
    },
    { partial: true },
  );
  em.persist(authSession);
  await em.flush();

  const token = app.get(TokenService).generateToken({
    sub: userId,
    email,
    type: 'employee',
    is_premium: isPremium,
    trial_ends_at: null,
    sid: authSession.id,
  });

  return { token, authSessionId: authSession.id };
}
