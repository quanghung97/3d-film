import { createHmac } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { EntityManager } from '@mikro-orm/postgresql';
import { LockMode } from '@mikro-orm/core';
import type { AppConfig } from '@/config/app.config';
import { AppException } from '@common/exceptions';
import { User } from '@/modules/users/entities/user.entity';
import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { SocialVerifierService } from '@/modules/auth/services/social-verifier.service';
import { JOURNAL_REAUTH_WINDOW_MS } from '../constants';
import type { ReauthPinDto } from '../dto';

@Injectable()
export class JournalPinReauthService {
  private readonly secret: string;

  constructor(
    private readonly em: EntityManager,
    private readonly verifier: SocialVerifierService,
    private readonly jwt: JwtService,
    @Inject('APP_CONFIG') config: AppConfig,
  ) {
    // Domain-separated key: this proof can never authenticate an access or refresh request.
    this.secret = createHmac('sha256', config.jwt.secret)
      .update('journal-pin-reset')
      .digest('hex');
  }

  async reauthenticate(
    userId: string,
    dto: ReauthPinDto,
  ): Promise<{ resetToken: string }> {
    const identity = await this.verifier.verify(dto.provider, dto.id_token);
    const providerUserId = identity.providerUserId?.trim();
    if (!providerUserId) throw new AppException('AUTH-005', 401);
    const linked = await this.em.findOne(
      UserOAuthIdentity,
      {
        provider: dto.provider,
        providerUserId,
        userId,
      },
      { fields: ['id'] },
    );
    if (!linked) {
      throw new AppException('AUTH-003', 403, { reason: 'account_mismatch' });
    }
    const stamp = await this.em.transactional(async (tx) => {
      const user = await tx.findOne(
        User,
        { id: userId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );
      if (!user) throw new AppException('AUTH-003', 403);
      // Serialize issuance and make successive proofs distinct, even within one millisecond.
      const issuedAt = Math.max(
        Date.now(),
        (user.journalReauthAt?.getTime() ?? 0) + 1,
      );
      user.journalReauthAt = new Date(issuedAt);
      await tx.flush();
      return issuedAt;
    });
    return {
      resetToken: this.jwt.sign(
        { sub: userId, stamp },
        {
          secret: this.secret,
          audience: 'journal-pin-reset',
          algorithm: 'HS256',
          expiresIn: JOURNAL_REAUTH_WINDOW_MS / 1000,
        },
      ),
    };
  }

  verify(token: string, userId: string): Date {
    try {
      const proof = this.jwt.verify<{ sub: string; stamp: number }>(token, {
        secret: this.secret,
        audience: 'journal-pin-reset',
        algorithms: ['HS256'],
      });
      if (proof.sub !== userId || !Number.isSafeInteger(proof.stamp))
        throw new Error('Invalid proof');
      return new Date(proof.stamp);
    } catch {
      throw new AppException('AUTH-003', 403, { reason: 'reauth_required' });
    }
  }
}
