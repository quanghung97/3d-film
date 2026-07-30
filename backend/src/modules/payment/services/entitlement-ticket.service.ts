import { Injectable, Inject } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import jwt from 'jsonwebtoken';
import { AppException } from '@common/exceptions';
import type { AppConfig } from '@/config/app.config';
import { Subscription } from '../entities/subscription.entity';
import { isSubscriptionActive } from './subscription-status.util';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';

/**
 * EntitlementTicketService — mints a compact ES256 JWS "entitlement ticket"
 * for a user, encoding their current Pro/Free tier so the mobile app can
 * verify it fully offline against the bundled public key.
 *
 * `tier` and `paidUntil` are derived from a single subscription read here
 * (mirroring EntitlementService.isPremium's active/trialing/grace-period
 * rules) so the two claims can never disagree with each other.
 */
@Injectable()
export class EntitlementTicketService {
  constructor(
    @InjectPinoLogger(EntitlementTicketService.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  async mintTicket(userId: string): Promise<string> {
    const now = new Date();

    const sub = await this.em.findOne(
      Subscription,
      {
        userId,
        currentPeriodEnd: { $gt: now },
      },
      { orderBy: { currentPeriodEnd: 'DESC' } },
    );

    const isPremium = isSubscriptionActive(
      sub,
      now,
      this.config.payment.gracePeriodDays,
    );
    const tier: 'pro' | 'free' = isPremium ? 'pro' : 'free';
    const paidUntil = isPremium && sub ? sub.currentPeriodEnd.getTime() : 0;

    const issuedAt = Date.now();
    const ticketExp =
      issuedAt + this.config.entitlement.ticketTtlDays * 24 * 60 * 60 * 1000;

    const { activeKid, signingKeys } = this.config.entitlement;
    const privateKey = signingKeys[activeKid];

    if (!activeKid || !privateKey) {
      this.logger.error(
        `Entitlement signing key not configured for kid "${activeKid}"`,
      );
      throw new AppException('PAY-010', 500);
    }

    return jwt.sign(
      {
        sub: userId,
        tier,
        paidUntil,
        issuedAt,
        ticketExp,
      },
      privateKey,
      {
        algorithm: 'ES256',
        keyid: activeKid,
        noTimestamp: true,
      },
    );
  }
}
