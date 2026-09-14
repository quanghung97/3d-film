// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { generateKeyPairSync } from 'crypto';
import jwt from 'jsonwebtoken';

import { EntitlementTicketService } from '@/modules/payment/services/entitlement-ticket.service';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { PaymentStateService } from '@/modules/payment/services/payment-state.service';
import { mockPinoLoggers } from '../../../config/logger-stub';

describe('EntitlementTicketService', () => {
  let service: EntitlementTicketService;
  let entitlement: { resolveActiveSubscription: jest.Mock };
  let paymentState: { getSnapshot: jest.Mock };
  let privateKeyPem: string;

  beforeEach(async () => {
    const { privateKey } = generateKeyPairSync('ec', {
      namedCurve: 'P-256',
      privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
      publicKeyEncoding: { type: 'spki', format: 'pem' },
    });
    privateKeyPem = privateKey;

    entitlement = { resolveActiveSubscription: jest.fn() };
    paymentState = { getSnapshot: jest.fn() };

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
        { provide: PaymentStateService, useValue: paymentState },
        { provide: 'APP_CONFIG', useValue: config },
        ...mockPinoLoggers('EntitlementTicketService'),
      ],
    }).compile();

    service = moduleRef.get(EntitlementTicketService);
  });

  it('mints tier=free / paidUntil=0 from a canonical Free snapshot', async () => {
    entitlement.resolveActiveSubscription.mockResolvedValue(null);
    paymentState.getSnapshot.mockResolvedValue({
      entitlement: { plan: 'free' },
      subscription: null,
    });

    const token = await service.mintTicket('u1');
    const decoded = jwt.decode(token) as Record<string, unknown>;

    expect(paymentState.getSnapshot).toHaveBeenCalledWith('u1');
    expect(entitlement.resolveActiveSubscription).not.toHaveBeenCalled();
    expect(decoded.sub).toBe('u1');
    expect(decoded.tier).toBe('free');
    expect(decoded.paidUntil).toBe(0);
  });

  it('mints tier=pro with paidUntil from the canonical Store snapshot', async () => {
    const periodEnd = new Date(Date.now() + 86400000);
    entitlement.resolveActiveSubscription.mockResolvedValue({
      currentPeriodEnd: periodEnd,
    });
    paymentState.getSnapshot.mockResolvedValue({
      entitlement: { plan: 'pro' },
      subscription: {
        currentPeriodEnd: periodEnd.toISOString(),
      },
    });

    const token = await service.mintTicket('u1');
    const decoded = jwt.decode(token) as Record<string, unknown>;

    expect(decoded.tier).toBe('pro');
    expect(decoded.paidUntil).toBe(periodEnd.getTime());
  });

  it('throws PAY-010 when the active signing key is not configured', async () => {
    paymentState.getSnapshot.mockResolvedValue({
      entitlement: { plan: 'free' },
      subscription: null,
    });

    const moduleRef = await Test.createTestingModule({
      providers: [
        EntitlementTicketService,
        { provide: EntitlementService, useValue: entitlement },
        { provide: PaymentStateService, useValue: paymentState },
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
