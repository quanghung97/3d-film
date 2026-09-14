import { Injectable, Inject } from '@nestjs/common';
import jwt from 'jsonwebtoken';
import { AppException } from '@common/exceptions';
import type { AppConfig } from '@/config/app.config';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { PaymentStateService } from './payment-state.service';

/**
 * EntitlementTicketService — mints a compact ES256 JWS "entitlement ticket"
 * for a user, encoding their current Pro/Free tier so the mobile app can
 * verify it fully offline against the bundled public key.
 *
 * `tier` and `paidUntil` are derived from the canonical Store snapshot, so a
 * legacy subscription row cannot grant offline access.
 */
@Injectable()
export class EntitlementTicketService {
  constructor(
    @InjectPinoLogger(EntitlementTicketService.name)
    private readonly logger: PinoLogger,
    private readonly paymentState: PaymentStateService,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  async mintTicket(userId: string): Promise<string> {
    const snapshot = await this.paymentState.getSnapshot(userId);
    const isPremium = snapshot.entitlement.plan === 'pro';
    const tier: 'pro' | 'free' = isPremium ? 'pro' : 'free';
    const paidUntil =
      isPremium && snapshot.subscription
        ? new Date(snapshot.subscription.currentPeriodEnd).getTime()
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
