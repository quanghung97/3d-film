import { Injectable, Inject } from '@nestjs/common';
import jwt from 'jsonwebtoken';
import { AppException } from '@common/exceptions';
import type { AppConfig } from '@/config/app.config';
import { EntitlementService } from './entitlement.service';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';

/**
 * EntitlementTicketService — mints a compact ES256 JWS "entitlement ticket"
 * for a user, encoding their current Pro/Free tier so the mobile app can
 * verify it fully offline against the bundled public key.
 *
 * `tier` and `paidUntil` are derived from `EntitlementService`'s canonical
 * subscription resolver (HIGH-28) so this ticket can never disagree with
 * `isPremium()`/`getTier()`/`SubscriptionService.getActiveSubscription()` on
 * which subscription is "the" active one — including which row wins when a
 * lifetime purchase overlaps a still-active legacy plan.
 */
@Injectable()
export class EntitlementTicketService {
  constructor(
    @InjectPinoLogger(EntitlementTicketService.name)
    private readonly logger: PinoLogger,
    private readonly entitlement: EntitlementService,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  async mintTicket(userId: string): Promise<string> {
    // HIGH-28: single canonical resolve, shared with isPremium/getTier and
    // SubscriptionService.getActiveSubscription — no separate active-window
    // definition or manual sort re-implemented here.
    const activeSub = await this.entitlement.resolveActiveSubscription(userId);
    const isPremium = activeSub !== null;
    const tier: 'pro' | 'free' = isPremium ? 'pro' : 'free';
    // HIGH-26: currentPeriodEnd is null for a Lifetime (never-expiring)
    // subscription. Encode that as a far-future-but-finite epoch ms — a JWT
    // claim must be valid JSON, and `Infinity` serializes to `null`.
    const paidUntil =
      isPremium && activeSub
        ? (activeSub.currentPeriodEnd?.getTime() ?? Number.MAX_SAFE_INTEGER)
        : 0;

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
