// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { generateKeyPairSync } from 'crypto';
import jwt from 'jsonwebtoken';

import { EntitlementTicketService } from '@/modules/payment/services/entitlement-ticket.service';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { mockPinoLoggers } from '../../../config/logger-stub';

describe('EntitlementTicketService', () => {
  let service: EntitlementTicketService;
  let entitlement: { resolveActiveSubscription: jest.Mock };
  let privateKeyPem: string;

  beforeEach(async () => {
    const { privateKey } = generateKeyPairSync('ec', {
      namedCurve: 'P-256',
      privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
      publicKeyEncoding: { type: 'spki', format: 'pem' },
    });
    privateKeyPem = privateKey;

    // HIGH-28: EntitlementTicketService now derives tier/paidUntil from
    // EntitlementService.resolveActiveSubscription() — the same canonical
    // selector used by isPremium/getTier/SubscriptionService — instead of
    // running its own subscription query, so it can never disagree with
    // them on which subscription is "the" active one.
    entitlement = { resolveActiveSubscription: jest.fn() };

    const config = {
      entitlement: {
        activeKid: 'kid1',
        signingKeys: { kid1: privateKeyPem },
        ticketTtlDays: 30,
      },
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementTicketService,
        { provide: EntitlementService, useValue: entitlement },
        { provide: 'APP_CONFIG', useValue: config },
        ...mockPinoLoggers('EntitlementTicketService'),
      ],
    }).compile();

    service = moduleRef.get(EntitlementTicketService);
  });

  it('mints tier=free / paidUntil=0 when there is no active subscription', async () => {
    entitlement.resolveActiveSubscription.mockResolvedValue(null);

    const token = await service.mintTicket('u1');
    const decoded = jwt.decode(token) as Record<string, unknown>;

    expect(entitlement.resolveActiveSubscription).toHaveBeenCalledWith('u1');
    expect(decoded.sub).toBe('u1');
    expect(decoded.tier).toBe('free');
    expect(decoded.paidUntil).toBe(0);
  });

  it('mints tier=pro with paidUntil from the canonically resolved subscription', async () => {
    const periodEnd = new Date(Date.now() + 86400000);
    entitlement.resolveActiveSubscription.mockResolvedValue({
      currentPeriodEnd: periodEnd,
    });

    const token = await service.mintTicket('u1');
    const decoded = jwt.decode(token) as Record<string, unknown>;

    expect(decoded.tier).toBe('pro');
    expect(decoded.paidUntil).toBe(periodEnd.getTime());
  });

  it('throws PAY-010 when the active signing key is not configured', async () => {
    entitlement.resolveActiveSubscription.mockResolvedValue(null);

    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementTicketService,
        { provide: EntitlementService, useValue: entitlement },
        {
          provide: 'APP_CONFIG',
          useValue: {
            entitlement: {
              activeKid: 'missing',
              signingKeys: {},
              ticketTtlDays: 30,
            },
          },
        },
        ...mockPinoLoggers('EntitlementTicketService'),
      ],
    }).compile();
    const svc = moduleRef.get(EntitlementTicketService);

    await expect(svc.mintTicket('u1')).rejects.toMatchObject({
      code: 'PAY-010',
    });
  });
});
